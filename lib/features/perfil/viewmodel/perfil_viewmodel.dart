import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/features/estufa/model/estufa_model.dart';
import '../data/perfil_repository.dart';
import '../model/perfil_cultivo_model.dart';

class PerfilViewModel extends ChangeNotifier {
  final PerfilRepository _repository;
  StreamSubscription<EstufaModel?>? _subscription;
  Timer? _sucessoTimer;

  final List<PerfilCultivoPreset> _perfis =
      List.of(PerfilCultivoPreset.padroes);

  EstufaModel? _remoto;
  String _perfilSelecionadoId = PerfilCultivoPreset.padroes.first.id;
  double _limiteUmidadeSoloMin = 55;
  double _limiteTemperaturaMax = 26;

  /// O usuário mexeu em algo que ainda não foi salvo.
  bool _alterado = false;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _salvoComSucesso = false;
  String? _errorMessage;

  PerfilViewModel({PerfilRepository? repository})
      : _repository = repository ?? PerfilRepository() {
    _listen();
  }

  List<PerfilCultivoPreset> get perfis => List.unmodifiable(_perfis);
  String get perfilSelecionadoId => _perfilSelecionadoId;
  double get limiteUmidadeSoloMin => _limiteUmidadeSoloMin;
  double get limiteTemperaturaMax => _limiteTemperaturaMax;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get salvoComSucesso => _salvoComSucesso;
  String? get errorMessage => _errorMessage;
  bool get modoAutomaticoAtivo => _remoto?.isManual == false;

  /// Tela igual ao que está gravado no banco.
  bool get sincronizado {
    final r = _remoto;
    if (r == null || _alterado) return false;
    return r.perfilAtivo == _perfilSelecionado.nome &&
        r.limiteUmidadeSoloMin.round() == _limiteUmidadeSoloMin.round() &&
        r.limiteTemperaturaMax.round() == _limiteTemperaturaMax.round();
  }

  PerfilCultivoPreset get _perfilSelecionado =>
      _perfis.firstWhere((p) => p.id == _perfilSelecionadoId);

  void _listen() {
    _subscription?.cancel();
    _subscription = _repository.watchEstufa().listen(
      (data) {
        _remoto = data;
        _isLoading = false;
        if (data != null && !_alterado) _carregarDoRemoto(data);
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar perfil: $error';
        notifyListeners();
        Future.delayed(const Duration(seconds: 5), () {
          if (!_disposed) _listen();
        });
      },
    );
  }

  static double _clamp(double v, double min, double max) =>
      v.clamp(min, max).toDouble();

  void _carregarDoRemoto(EstufaModel r) {
    final umidade = _clamp(
      r.limiteUmidadeSoloMin,
      LimitesAutomacao.umidadeSoloMin,
      LimitesAutomacao.umidadeSoloMax,
    );
    final temperatura = _clamp(
      r.limiteTemperaturaMax,
      LimitesAutomacao.temperaturaMin,
      LimitesAutomacao.temperaturaMax,
    );

    final idx = _perfis.indexWhere(
      (p) => p.nome.toLowerCase() == r.perfilAtivo.toLowerCase(),
    );
    final idxPersonalizado = _perfis.indexWhere((p) => p.isPersonalizado);

    if (idx < 0 || _perfis[idx].isPersonalizado) {
      _perfis[idxPersonalizado] = _perfis[idxPersonalizado].copyWith(
        umidadeSoloMin: umidade.round(),
        temperaturaMax: temperatura.round(),
      );
      _perfilSelecionadoId = PerfilCultivoPreset.idPersonalizado;
    } else {
      _perfilSelecionadoId = _perfis[idx].id;
    }
    _limiteUmidadeSoloMin = umidade;
    _limiteTemperaturaMax = temperatura;
  }

  void selecionarPerfil(String id) {
    final perfil = _perfis.firstWhere((p) => p.id == id);
    _perfilSelecionadoId = perfil.id;
    _limiteUmidadeSoloMin = perfil.umidadeSoloMin.toDouble();
    _limiteTemperaturaMax = perfil.temperaturaMax.toDouble();
    _alterado = true;
    _salvoComSucesso = false;
    notifyListeners();
  }

  /// Mexer nos sliders transforma a seleção em "Personalizado".
  void ajustarLimites({double? umidade, double? temperatura}) {
    if (umidade != null) _limiteUmidadeSoloMin = umidade;
    if (temperatura != null) _limiteTemperaturaMax = temperatura;

    final idx = _perfis.indexWhere((p) => p.isPersonalizado);
    _perfis[idx] = _perfis[idx].copyWith(
      umidadeSoloMin: _limiteUmidadeSoloMin.round(),
      temperaturaMax: _limiteTemperaturaMax.round(),
    );
    _perfilSelecionadoId = PerfilCultivoPreset.idPersonalizado;
    _alterado = true;
    _salvoComSucesso = false;
    notifyListeners();
  }

  Future<void> salvarEAtivarAutomatico() async {
    if (_isSaving) return;
    _isSaving = true;
    _errorMessage = null;
    _salvoComSucesso = false;
    notifyListeners();

    try {
      await _repository.salvarPerfilEAtivarAutomatico(
        nomePerfil: _perfilSelecionado.nome,
        limiteUmidadeSoloMin: _limiteUmidadeSoloMin.round(),
        limiteTemperaturaMax: _limiteTemperaturaMax.round(),
      );
      _remoto = _remoto?.aplicar({
        DbKeys.perfilAtivo: _perfilSelecionado.nome,
        DbKeys.limiteUmidadeSoloMin: _limiteUmidadeSoloMin.round(),
        DbKeys.limiteTemperaturaMax: _limiteTemperaturaMax.round(),
        DbKeys.modoOperacao: ModoOperacao.automatico.dbValue,
      });
      _alterado = false;
      _salvoComSucesso = true;
      _sucessoTimer?.cancel();
      _sucessoTimer = Timer(const Duration(seconds: 2), () {
        _salvoComSucesso = false;
        notifyListeners();
      });
    } catch (e) {
      _errorMessage = 'Erro ao salvar perfil: $e';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void limparErro() {
    _errorMessage = null;
    notifyListeners();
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
    _sucessoTimer?.cancel();
    super.dispose();
  }
}
