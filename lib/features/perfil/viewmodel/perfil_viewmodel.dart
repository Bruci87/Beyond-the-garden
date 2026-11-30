import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/perfil_repository.dart';
import '../model/perfil_cultivo_model.dart';

class PerfilViewModel extends ChangeNotifier {
  final PerfilRepository _repository;
  StreamSubscription<PerfilCultivoModel?>? _subscription;

  PerfilCultivoModel? _perfil;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  PerfilViewModel({PerfilRepository? repository})
      : _repository = repository ?? PerfilRepository() {
    _listenPerfil();
  }

  PerfilCultivoModel? get perfil => _perfil;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  void _listenPerfil() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.watchPerfilCultivo().listen(
          (data) {
        _perfil = data ??
            const PerfilCultivoModel(
              nomeCultivo: 'Cultivo Padrão',
              temperaturaIdeal: 24.0,
              umidadeArIdeal: 65.0,
              umidadeSoloIdeal: 60.0,
              luminosidadeIdeal: 650.0,
              modoAutomatico: true,
            );
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar perfil de cultivo: $error';
        notifyListeners();
      },
    );
  }

  Future<void> salvarPerfil({
    required String nomeCultivo,
    required double temperaturaIdeal,
    required double umidadeArIdeal,
    required double umidadeSoloIdeal,
    required double luminosidadeIdeal,
    required bool modoAutomatico,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final novoPerfil = PerfilCultivoModel(
      nomeCultivo:
      nomeCultivo.trim().isEmpty ? 'Cultivo Padrão' : nomeCultivo.trim(),
      temperaturaIdeal: temperaturaIdeal,
      umidadeArIdeal: umidadeArIdeal,
      umidadeSoloIdeal: umidadeSoloIdeal,
      luminosidadeIdeal: luminosidadeIdeal,
      modoAutomatico: modoAutomatico,
    );

    try {
      await _repository.salvarPerfilCultivo(novoPerfil);
      _perfil = novoPerfil;
    } catch (e) {
      _errorMessage = 'Erro ao guardar perfil: $e';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> toggleModoAutomatico(bool valor) async {
    final atual = _perfil;
    if (atual == null) return;

    _perfil = atual.copyWith(modoAutomatico: valor);
    notifyListeners();

    try {
      await _repository.atualizarModoAutomatico(valor);
    } catch (e) {
      _errorMessage = 'Erro ao atualizar modo automático: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}