import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/database/supabase_service.dart';
import '../model/estufa_model.dart';

class EstufaRepository {
  final SupabaseService _service;
  final String table;
  final String estufaId;

  EstufaRepository({
    SupabaseService? service,
    this.table = DbKeys.tabelaEstufa,
    this.estufaId = DbKeys.estufaId,
  }) : _service = service ?? SupabaseService();

  Stream<EstufaModel?> watchEstufa() {
    return _service.streamRow(table, estufaId).map(
          (data) => data == null ? null : EstufaModel.fromMap(data),
        );
  }

  Future<EstufaModel?> getEstufa() async {
    final data = await _service.getRow(table, estufaId);
    return data == null ? null : EstufaModel.fromMap(data);
  }

  /// Grava alterações parciais. As chaves devem ser colunas de [DbKeys].
  Future<void> atualizar(Map<String, dynamic> alteracoes) {
    return _service.updateRow(table, estufaId, alteracoes);
  }

  Future<void> definirModo(ModoOperacao modo) =>
      atualizar({DbKeys.modoOperacao: modo.dbValue});

  /// Salva o perfil de cultivo e coloca a estufa em modo automático.
  Future<void> salvarPerfil({
    required String nomePerfil,
    required int limiteUmidadeSoloMin,
    required int limiteTemperaturaMax,
  }) {
    return atualizar({
      DbKeys.perfilAtivo: nomePerfil,
      DbKeys.limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      DbKeys.limiteTemperaturaMax: limiteTemperaturaMax,
      DbKeys.modoOperacao: ModoOperacao.automatico.dbValue,
    });
  }
}
