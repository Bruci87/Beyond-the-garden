import 'package:beyondtgarden/core/constants/db_keys.dart';

/// Perfil de cultivo ativo e limites do modo automático
/// (guardados na mesma linha da estufa que o ESP32 lê).
class PerfilCultivoModel {
  final String nomeCultivo;
  final double limiteUmidadeSoloMin;
  final double limiteTemperaturaMax;
  final bool modoAutomatico;

  const PerfilCultivoModel({
    required this.nomeCultivo,
    required this.limiteUmidadeSoloMin,
    required this.limiteTemperaturaMax,
    required this.modoAutomatico,
  });

  factory PerfilCultivoModel.fromMap(Map<String, dynamic> map) {
    return PerfilCultivoModel(
      nomeCultivo: map[DbKeys.perfilAtivo] as String? ?? 'Personalizado',
      limiteUmidadeSoloMin:
          (map[DbKeys.limiteUmidadeSoloMin] as num?)?.toDouble() ?? 50,
      limiteTemperaturaMax:
          (map[DbKeys.limiteTemperaturaMax] as num?)?.toDouble() ?? 28,
      modoAutomatico: map[DbKeys.modoOperacao] == DbKeys.modoAutomatico,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbKeys.perfilAtivo: nomeCultivo,
      DbKeys.limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      DbKeys.limiteTemperaturaMax: limiteTemperaturaMax,
      DbKeys.modoOperacao:
          modoAutomatico ? DbKeys.modoAutomatico : DbKeys.modoManual,
    };
  }

  PerfilCultivoModel copyWith({
    String? nomeCultivo,
    double? limiteUmidadeSoloMin,
    double? limiteTemperaturaMax,
    bool? modoAutomatico,
  }) {
    return PerfilCultivoModel(
      nomeCultivo: nomeCultivo ?? this.nomeCultivo,
      limiteUmidadeSoloMin: limiteUmidadeSoloMin ?? this.limiteUmidadeSoloMin,
      limiteTemperaturaMax: limiteTemperaturaMax ?? this.limiteTemperaturaMax,
      modoAutomatico: modoAutomatico ?? this.modoAutomatico,
    );
  }
}
