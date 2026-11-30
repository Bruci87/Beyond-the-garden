class PerfilCultivoModel {
  final String nomeCultivo;
  final double temperaturaIdeal;
  final double umidadeArIdeal;
  final double umidadeSoloIdeal;
  final double luminosidadeIdeal;
  final bool modoAutomatico;

  const PerfilCultivoModel({
    required this.nomeCultivo,
    required this.temperaturaIdeal,
    required this.umidadeArIdeal,
    required this.umidadeSoloIdeal,
    required this.luminosidadeIdeal,
    required this.modoAutomatico,
  });

  factory PerfilCultivoModel.fromMap(Map<String, dynamic> map) {
    return PerfilCultivoModel(
      nomeCultivo: map['nome_cultivo'] as String? ?? 'Cultivo Padrão',
      temperaturaIdeal:
      (map['temperatura_ideal'] as num?)?.toDouble() ?? 25.0,
      umidadeArIdeal: (map['umidade_ar_ideal'] as num?)?.toDouble() ?? 65.0,
      umidadeSoloIdeal:
      (map['umidade_solo_ideal'] as num?)?.toDouble() ?? 55.0,
      luminosidadeIdeal:
      (map['luminosidade_ideal'] as num?)?.toDouble() ?? 700.0,
      modoAutomatico: map['modo_automatico'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome_cultivo': nomeCultivo,
      'temperatura_ideal': temperaturaIdeal,
      'umidade_ar_ideal': umidadeArIdeal,
      'umidade_solo_ideal': umidadeSoloIdeal,
      'luminosidade_ideal': luminosidadeIdeal,
      'modo_automatico': modoAutomatico,
    };
  }

  PerfilCultivoModel copyWith({
    String? nomeCultivo,
    double? temperaturaIdeal,
    double? umidadeArIdeal,
    double? umidadeSoloIdeal,
    double? luminosidadeIdeal,
    bool? modoAutomatico,
  }) {
    return PerfilCultivoModel(
      nomeCultivo: nomeCultivo ?? this.nomeCultivo,
      temperaturaIdeal: temperaturaIdeal ?? this.temperaturaIdeal,
      umidadeArIdeal: umidadeArIdeal ?? this.umidadeArIdeal,
      umidadeSoloIdeal: umidadeSoloIdeal ?? this.umidadeSoloIdeal,
      luminosidadeIdeal: luminosidadeIdeal ?? this.luminosidadeIdeal,
      modoAutomatico: modoAutomatico ?? this.modoAutomatico,
    );
  }
}