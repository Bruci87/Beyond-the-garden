import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/services/supabase_service.dart';
import '../model/estufa_model.dart';

class EstufaRepository {
  final SupabaseService _service;
  final String estufaId;

  EstufaRepository({
    SupabaseService? service,
    this.estufaId = DbKeys.estufaId,
  }) : _service = service ?? SupabaseService();

  Stream<EstufaModel?> watchEstufa() {
    return _service.streamRow(DbKeys.estufaTable, estufaId).map(
          (row) => row == null ? null : EstufaModel.fromMap(row),
        );
  }

  Future<EstufaModel?> getEstufa() async {
    final row = await _service.getRow(DbKeys.estufaTable, estufaId);
    return row == null ? null : EstufaModel.fromMap(row);
  }

  Future<void> definirModoOperacao(String modo) =>
      _enviar({DbKeys.modoOperacao: modo});

  Future<void> definirBomba(bool ligada) => _enviar({DbKeys.bomba: ligada});

  Future<void> definirCooler(bool ligado) => _enviar({DbKeys.cooler: ligado});

  Future<void> definirAnguloJanela(int angulo) =>
      _enviar({DbKeys.anguloJanela: angulo.clamp(0, 180)});

  Future<void> definirIrrigacaoRapida(bool ativa) =>
      _enviar({DbKeys.irrigacaoRapida: ativa});

  Future<void> definirVentilacaoMaxima(bool ativa) =>
      _enviar({DbKeys.ventilacaoMaxima: ativa});

  Future<void> definirModoEconomico(bool ativo) =>
      _enviar({DbKeys.modoEconomico: ativo});

  Future<void> _enviar(Map<String, dynamic> data) =>
      _service.updateRow(DbKeys.estufaTable, estufaId, data);
}
