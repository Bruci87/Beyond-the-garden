import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/estufa_repository.dart';
import '../model/estufa_model.dart';

class EstufaViewModel extends ChangeNotifier {
  final EstufaRepository _repository;
  StreamSubscription<EstufaModel?>? _subscription;

  EstufaModel? _estufa;
  bool _isLoading = true;
  String? _errorMessage;

  EstufaViewModel({EstufaRepository? repository})
      : _repository = repository ?? EstufaRepository() {
    _listenEstufa();
  }

  EstufaModel? get estufa => _estufa;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _listenEstufa() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _repository.watchEstufa().listen(
          (data) {
        _estufa = data;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Erro ao carregar dados da estufa: $error';
        notifyListeners();
      },
    );
  }

  Future<void> toggleIrrigacao(bool value) async {
    await _atualizarAtuador(irrigacaoAtiva: value);
  }

  Future<void> toggleVentilacao(bool value) async {
    await _atualizarAtuador(ventilacaoAtiva: value);
  }

  Future<void> toggleLuz(bool value) async {
    await _atualizarAtuador(luzAtiva: value);
  }

  Future<void> _atualizarAtuador({
    bool? irrigacaoAtiva,
    bool? ventilacaoAtiva,
    bool? luzAtiva,
  }) async {
    final current = _estufa;
    if (current != null) {
      _estufa = current.copyWith(
        irrigacaoAtiva: irrigacaoAtiva ?? current.irrigacaoAtiva,
        ventilacaoAtiva: ventilacaoAtiva ?? current.ventilacaoAtiva,
        luzAtiva: luzAtiva ?? current.luzAtiva,
      );
      notifyListeners();
    }

    try {
      await _repository.atualizarAtuadores(
        irrigacaoAtiva: irrigacaoAtiva,
        ventilacaoAtiva: ventilacaoAtiva,
        luzAtiva: luzAtiva,
      );
    } catch (e) {
      _errorMessage = 'Falha ao atualizar atuador: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}