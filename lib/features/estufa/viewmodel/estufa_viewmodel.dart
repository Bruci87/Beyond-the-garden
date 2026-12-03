import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/services/voice_service.dart';
import '../data/estufa_repository.dart';
import '../model/estufa_model.dart';
import 'comando_voz.dart';

class EstufaViewModel extends ChangeNotifier {
  final EstufaRepository _repository;
  final VoiceService _voiceService;
  StreamSubscription<EstufaModel?>? _subscription;

  Timer? _anguloDebounce;
  int? _anguloLocal; // valor do slider ainda não confirmado pelo Supabase

  EstufaModel? _estufa;
  bool _isLoading = true;
  bool _ouvindo = false;
  String? _errorMessage;

  EstufaViewModel({EstufaRepository? repository, VoiceService? voiceService})
      : _repository = repository ?? EstufaRepository(),
        _voiceService = voiceService ?? VoiceService() {
    _listenEstufa();
  }

  EstufaModel? get estufa => _estufa;
  bool get isLoading => _isLoading;
  bool get ouvindo => _ouvindo;
  String? get errorMessage => _errorMessage;

  void limparErro() {
    _errorMessage = null;
    notifyListeners();
  }

  void _listenEstufa() {
    _subscription?.cancel();
    _subscription = _repository.watchEstufa().listen(
      (data) {
        final angulo = _anguloLocal;
        _estufa = (data != null && angulo != null)
            ? data.copyWith(anguloJanela: angulo)
            : data;
        _isLoading = false;
        _errorMessage =
            data == null ? 'Estufa não encontrada no Supabase.' : null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar dados da estufa: $error';
        notifyListeners();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Comandos
  // ---------------------------------------------------------------------------

  Future<void> definirModoManual(bool manual) {
    final modo = manual ? DbKeys.modoManual : DbKeys.modoAutomatico;
    return _executar(
      (e) => e.copyWith(modoOperacao: modo),
      () => _repository.definirModoOperacao(modo),
    );
  }

  Future<void> toggleBomba(bool v) => _executar(
        (e) => e.copyWith(bomba: v),
        () => _repository.definirBomba(v),
      );

  Future<void> toggleCooler(bool v) => _executar(
        (e) => e.copyWith(cooler: v),
        () => _repository.definirCooler(v),
      );

  /// Atualiza a UI na hora e envia ao Supabase 250 ms depois que o slider para.
  void alterarAnguloJanela(double angulo) {
    final valor = angulo.round().clamp(0, 180);
    _anguloLocal = valor;
    final atual = _estufa;
    if (atual != null) {
      _estufa = atual.copyWith(anguloJanela: valor);
      notifyListeners();
    }
    _anguloDebounce?.cancel();
    _anguloDebounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        await _repository.definirAnguloJanela(valor);
      } catch (e) {
        _errorMessage = 'Falha ao enviar ângulo da janela: $e';
        notifyListeners();
      } finally {
        if (_anguloLocal == valor) _anguloLocal = null;
      }
    });
  }

  Future<void> definirAnguloJanela(int angulo) => _executar(
        (e) => e.copyWith(anguloJanela: angulo),
        () => _repository.definirAnguloJanela(angulo),
      );

  Future<void> toggleIrrigacaoRapida(bool v) => _executar(
        (e) => e.copyWith(irrigacaoRapida: v),
        () => _repository.definirIrrigacaoRapida(v),
      );

  Future<void> toggleVentilacaoMaxima(bool v) => _executar(
        (e) => e.copyWith(ventilacaoMaxima: v),
        () => _repository.definirVentilacaoMaxima(v),
      );

  Future<void> toggleModoEconomico(bool v) => _executar(
        (e) => e.copyWith(modoEconomico: v),
        () => _repository.definirModoEconomico(v),
      );

  /// Atualização otimista: aplica localmente e envia; o stream Realtime confirma/corrige depois.
  Future<void> _executar(
    EstufaModel Function(EstufaModel) aplicarLocal,
    Future<void> Function() enviar,
  ) async {
    final atual = _estufa;
    if (atual != null) {
      _estufa = aplicarLocal(atual);
      notifyListeners();
    }
    try {
      await enviar();
    } catch (e) {
      _estufa = atual;
      _errorMessage = 'Falha ao enviar comando: $e';
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Voz
  // ---------------------------------------------------------------------------

  /// Escuta o microfone, interpreta e executa. Retorna a mensagem para mostrar ao usuário.
  Future<String> ouvirComandoVoz() async {
    if (_ouvindo) return 'Já estou ouvindo…';
    _ouvindo = true;
    notifyListeners();
    try {
      final texto = await _voiceService.ouvirComando();
      if (texto == null || texto.isEmpty) {
        return 'Não ouvi nada. Verifique a permissão do microfone e tente de novo.';
      }
      return executarTexto(texto);
    } catch (e) {
      return 'Erro no reconhecimento de voz: $e';
    } finally {
      _ouvindo = false;
      notifyListeners();
    }
  }

  /// Interpreta um texto (falado ou tocado nos atalhos) e envia o comando.
  Future<String> executarTexto(String texto) async {
    final comando = InterpretadorComandoVoz.interpretar(texto);
    if (comando == null) return '"$texto": comando não reconhecido.';

    final atual = _estufa;
    if (atual == null) return 'Sem conexão com a estufa.';
    if (comando.exigeModoManual && !atual.isManual) {
      return '"${comando.descricao}" só funciona no modo manual.';
    }

    _errorMessage = null;
    switch (comando.acao) {
      case AcaoVoz.ligarBomba:
        await toggleBomba(true);
      case AcaoVoz.desligarBomba:
        await toggleBomba(false);
      case AcaoVoz.ligarCooler:
        await toggleCooler(true);
      case AcaoVoz.desligarCooler:
        await toggleCooler(false);
      case AcaoVoz.abrirJanela:
        await definirAnguloJanela(180);
      case AcaoVoz.fecharJanela:
        await definirAnguloJanela(0);
      case AcaoVoz.ativarVentilacao:
        await toggleVentilacaoMaxima(true);
      case AcaoVoz.desativarVentilacao:
        await toggleVentilacaoMaxima(false);
      case AcaoVoz.irrigacaoRapida:
        await toggleIrrigacaoRapida(true);
      case AcaoVoz.ativarModoEconomico:
        await toggleModoEconomico(true);
      case AcaoVoz.desativarModoEconomico:
        await toggleModoEconomico(false);
      case AcaoVoz.modoAutomatico:
        await definirModoManual(false);
      case AcaoVoz.modoManual:
        await definirModoManual(true);
    }
    return _errorMessage ?? 'Comando enviado: ${comando.descricao}';
  }

  @override
  void dispose() {
    _anguloDebounce?.cancel();
    _subscription?.cancel();
    _voiceService.pararEscuta();
    super.dispose();
  }
}
