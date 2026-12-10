import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/networks/network_info.dart';
import 'package:beyondtgarden/core/services/voice_command_parser.dart';
import 'package:beyondtgarden/core/services/voice_service.dart';
import '../data/estufa_repository.dart';
import '../model/estufa_model.dart';
import 'comando_voz.dart';

class EstufaViewModel extends ChangeNotifier {
  /// Sem leitura nova do ESP32 por mais que isso => considerado offline.
  static const Duration limiteSemDados = Duration(minutes: 2);

  final EstufaRepository _repository;
  final NetworkInfo _networkInfo;
  final VoiceService _voiceService;

  StreamSubscription<EstufaModel?>? _subscription;
  StreamSubscription<bool>? _connectivitySub;
  Timer? _retryTimer;
  Timer? _relogio;

  Timer? _anguloDebounce;
  int? _anguloLocal; // valor do slider ainda não confirmado pelo Supabase

  EstufaModel? _estufa;
  bool _isLoading = true;
  bool _isOnline = true;
  bool _ouvindo = false;
  String? _errorMessage;
  String? _feedbackVoz;

  EstufaViewModel({
    EstufaRepository? repository,
    NetworkInfo? networkInfo,
    VoiceService? voiceService,
  })  : _repository = repository ?? EstufaRepository(),
        _networkInfo = networkInfo ?? NetworkInfo(),
        _voiceService = voiceService ?? VoiceService() {
    _listenEstufa();
    _listenConectividade();
    // Atualiza textos relativos ("há 2 min") periodicamente.
    _relogio = Timer.periodic(
      const Duration(seconds: 30),
      (_) => notifyListeners(),
    );
  }

  EstufaModel? get estufa => _estufa;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  bool get ouvindo => _ouvindo;
  String? get errorMessage => _errorMessage;
  String? get feedbackVoz => _feedbackVoz;
  bool get isManual => _estufa?.isManual ?? true;

  /// `true` se o ESP32 enviou dados recentemente.
  bool get estufaRespondendo {
    final ultima = _estufa?.ultimaAtualizacao;
    if (ultima == null) return false;
    return DateTime.now().difference(ultima) < limiteSemDados;
  }

  // ---------------------------------------------------------------------------
  // Leitura em tempo real
  // ---------------------------------------------------------------------------

  void _listenEstufa() {
    _retryTimer?.cancel();
    _subscription?.cancel();
    _subscription = _repository.watchEstufa().listen(
      (data) {
        _estufa = data;
        _isLoading = false;
        _errorMessage = data == null
            ? 'Estufa "${_repository.estufaId}" não encontrada no banco.'
            : null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar dados da estufa: $error';
        notifyListeners();
        _agendarNovaTentativa();
      },
    );
  }

  void _agendarNovaTentativa() {
    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 5), _listenEstufa);
  }

  void _listenConectividade() {
    _networkInfo.isConnected.then(_setOnline).catchError((_) {});
    _connectivitySub = _networkInfo.onConnectivityChanged.listen(_setOnline);
  }

  void _setOnline(bool online) {
    final voltou = online && !_isOnline;
    _isOnline = online;
    notifyListeners();
    if (voltou) _listenEstufa();
  }

  Future<void> recarregar() async {
    _isLoading = _estufa == null;
    notifyListeners();
    _listenEstufa();
  }

  void limparErro() {
    _errorMessage = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Comandos
  // ---------------------------------------------------------------------------

  Future<void> _atualizar(Map<String, dynamic> alteracoes) async {
    if (alteracoes.isEmpty) return;
    final anterior = _estufa;

    // Atualização otimista: a UI responde na hora e o Realtime confirma depois.
    if (anterior != null) {
      _estufa = anterior.aplicar(alteracoes);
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
      await _repository.atualizar(alteracoes);
    } catch (e) {
      _estufa = anterior;
      _errorMessage = _isOnline
          ? 'Falha ao enviar comando: $e'
          : 'Sem conexão com a internet. Comando não enviado.';
      notifyListeners();
    }
  }

  Future<void> definirModo(ModoOperacao modo) =>
      _atualizar({DbKeys.modoOperacao: modo.dbValue});

  Future<void> setBomba(bool ligada) => _atualizar({DbKeys.bomba: ligada});

  Future<void> setCooler(bool ligado) => _atualizar({DbKeys.cooler: ligado});

  Future<void> setAnguloJanela(double angulo) =>
      _atualizar({DbKeys.anguloJanela: angulo.round().clamp(0, 180)});

  Future<void> toggleIrrigacaoRapida() => _atualizar(
        {DbKeys.irrigacaoRapida: !(_estufa?.irrigacaoRapida ?? false)},
      );

  Future<void> toggleVentilacaoMaxima() => _atualizar(
        {DbKeys.ventilacaoMaxima: !(_estufa?.ventilacaoMaxima ?? false)},
      );

  Future<void> toggleModoEconomico() => _atualizar(
        {DbKeys.modoEconomico: !(_estufa?.modoEconomico ?? false)},
      );

  // ---------------------------------------------------------------------------
  // Voz
  // ---------------------------------------------------------------------------

  /// Executa um comando em texto (falado ou tocado em um atalho).
  Future<void> executarTexto(String texto) async {
    final comando = VoiceCommandParser.interpretar(texto);
    if (comando == null) {
      _feedbackVoz = 'Não entendi: "$texto"';
      notifyListeners();
      return;
    }
    if (comando.exigeModoManual && !isManual) {
      _feedbackVoz =
          '"$texto": mude para o modo manual para controlar os atuadores.';
      notifyListeners();
      return;
    }
    _feedbackVoz = '${comando.descricao} ✓';
    notifyListeners();
    await _atualizar(comando.alteracoes);
  }

  Future<void> ouvirComandoVoz() async {
    if (_ouvindo) {
      await _voiceService.pararEscuta();
      return;
    }
    _ouvindo = true;
    _feedbackVoz = 'Ouvindo...';
    notifyListeners();

    try {
      final texto = await _voiceService.ouvirComando();
      _ouvindo = false;
      if (texto == null || texto.isEmpty) {
        _feedbackVoz =
            'Nenhum comando reconhecido. Verifique a permissão do microfone.';
        notifyListeners();
        return;
      }
      await executarTexto(texto);
    } catch (e) {
      _ouvindo = false;
      _feedbackVoz = 'Erro no reconhecimento de voz: $e';
      notifyListeners();
    }
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _connectivitySub?.cancel();
    _retryTimer?.cancel();
    _relogio?.cancel();
    _voiceService.pararEscuta();
    super.dispose();
  }
}
