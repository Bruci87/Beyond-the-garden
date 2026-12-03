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
    _subscription?.cancel();
    _subscription = _repository.watchPerfilCultivo().listen(
      (data) {
        _perfil = data;
        _isLoading = false;
        _errorMessage = data == null ? 'Estufa não encontrada no Supabase.' : null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar perfil de cultivo: $error';
        notifyListeners();
      },
    );
  }

  /// Envia o perfil/limites e coloca a estufa em modo automático.
  Future<bool> salvarEAtivarAutomatico({
    required String nomeCultivo,
    required double limiteUmidadeSoloMin,
    required double limiteTemperaturaMax,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final novoPerfil = PerfilCultivoModel(
      nomeCultivo:
          nomeCultivo.trim().isEmpty ? 'Personalizado' : nomeCultivo.trim(),
      limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      limiteTemperaturaMax: limiteTemperaturaMax,
      modoAutomatico: true,
    );

    try {
      await _repository.salvarPerfilCultivo(novoPerfil);
      _perfil = novoPerfil;
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar perfil: $e';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> toggleModoAutomatico(bool valor) async {
    final atual = _perfil;
    if (atual != null) {
      _perfil = atual.copyWith(modoAutomatico: valor);
      notifyListeners();
    }

    try {
      await _repository.atualizarModoAutomatico(valor);
    } catch (e) {
      _perfil = atual;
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
