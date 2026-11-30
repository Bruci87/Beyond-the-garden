import 'package:beyondtgarden/core/services/firestore_service.dart';
import '../model/perfil_cultivo_model.dart';

class PerfilRepository {
  final FirestoreService _firestoreService;
  final String collection;
  final String docId;

  PerfilRepository({
    FirestoreService? firestoreService,
    this.collection = 'perfis_cultivo',
    this.docId = 'default',
  }) : _firestoreService = firestoreService ?? FirestoreService();

  Stream<PerfilCultivoModel?> watchPerfilCultivo() {
    return _firestoreService.streamDocument(collection, docId).map((data) {
      if (data == null) return null;
      return PerfilCultivoModel.fromMap(Map<String, dynamic>.from(data));
    });
  }

  Future<PerfilCultivoModel?> getPerfilCultivo() async {
    final data = await _firestoreService.getDocument(collection, docId);
    if (data == null) return null;
    return PerfilCultivoModel.fromMap(Map<String, dynamic>.from(data));
  }

  Future<void> salvarPerfilCultivo(PerfilCultivoModel perfil) async {
    await _firestoreService.updateDocument(collection, docId, perfil.toMap());
  }

  Future<void> atualizarModoAutomatico(bool ativo) async {
    await _firestoreService.updateDocument(
      collection,
      docId,
      {'modo_automatico': ativo},
    );
  }
}