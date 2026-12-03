import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/services/supabase_service.dart';
import '../model/perfil_cultivo_model.dart';

class PerfilRepository {
  final SupabaseService _service;
  final String estufaId;

  PerfilRepository({
    SupabaseService? service,
    this.estufaId = DbKeys.estufaId,
  }) : _service = service ?? SupabaseService();

  Stream<PerfilCultivoModel?> watchPerfilCultivo() {
    return _service.streamRow(DbKeys.estufaTable, estufaId).map(
          (row) => row == null ? null : PerfilCultivoModel.fromMap(row),
        );
  }

  Future<PerfilCultivoModel?> getPerfilCultivo() async {
    final row = await _service.getRow(DbKeys.estufaTable, estufaId);
    return row == null ? null : PerfilCultivoModel.fromMap(row);
  }

  Future<void> salvarPerfilCultivo(PerfilCultivoModel perfil) {
    return _service.updateRow(DbKeys.estufaTable, estufaId, perfil.toMap());
  }

  Future<void> atualizarModoAutomatico(bool ativo) {
    return _service.updateRow(DbKeys.estufaTable, estufaId, {
      DbKeys.modoOperacao: ativo ? DbKeys.modoAutomatico : DbKeys.modoManual,
    });
  }
}
