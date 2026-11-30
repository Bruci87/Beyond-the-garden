import 'package:beyondtgarden/core/services/firestore_service.dart';
import '../model/estufa_model.dart';

class EstufaRepository {
  final FirestoreService _firestoreService;
  final String collection;
  final String docId;

  EstufaRepository({
    FirestoreService? firestoreService,
    this.collection = 'estufas',
    this.docId = 'default',
  }) : _firestoreService = firestoreService ?? FirestoreService();

  Stream<EstufaModel?> watchEstufa() {
    return _firestoreService.streamDocument(collection, docId).map((data) {
      if (data == null) return null;
      return EstufaModel.fromMap(data);
    });
  }

  Future<EstufaModel?> getEstufa() async {
    final data = await _firestoreService.getDocument(collection, docId);
    if (data == null) return null;
    return EstufaModel.fromMap(data);
  }

  Future<void> atualizarAtuadores({
    bool? irrigacaoAtiva,
    bool? ventilacaoAtiva,
    bool? luzAtiva,
  }) async {
    final payload = <String, dynamic>{
      if (irrigacaoAtiva != null) 'irrigacao_ativa': irrigacaoAtiva,
      if (ventilacaoAtiva != null) 'ventilacao_ativa': ventilacaoAtiva,
      if (luzAtiva != null) 'luz_ativa': luzAtiva,
    };
    if (payload.isEmpty) return;

    await _firestoreService.updateDocument(collection, docId, payload);
  }
}