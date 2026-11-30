class EstufaModel {
  final double temperatura;
  final double umidadeAr;
  final double umidadeSolo;
  final double luminosidade;
  final bool irrigacaoAtiva;
  final bool ventilacaoAtiva;
  final bool luzAtiva;

  const EstufaModel({
    required this.temperatura,
    required this.umidadeAr,
    required this.umidadeSolo,
    required this.luminosidade,
    required this.irrigacaoAtiva,
    required this.ventilacaoAtiva,
    required this.luzAtiva,
  });

  factory EstufaModel.fromMap(Map<String, dynamic> map) {
    return EstufaModel(
      temperatura: (map['temperatura'] as num?)?.toDouble() ?? 0.0,
      umidadeAr: (map['umidade_ar'] as num?)?.toDouble() ?? 0.0,
      umidadeSolo: (map['umidade_solo'] as num?)?.toDouble() ?? 0.0,
      luminosidade: (map['luminosidade'] as num?)?.toDouble() ?? 0.0,
      irrigacaoAtiva: map['irrigacao_ativa'] as bool? ?? false,
      ventilacaoAtiva: map['ventilacao_ativa'] as bool? ?? false,
      luzAtiva: map['luz_ativa'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperatura': temperatura,
      'umidade_ar': umidadeAr,
      'umidade_solo': umidadeSolo,
      'luminosidade': luminosidade,
      'irrigacao_ativa': irrigacaoAtiva,
      'ventilacao_ativa': ventilacaoAtiva,
      'luz_ativa': luzAtiva,
    };
  }

  EstufaModel copyWith({
    double? temperatura,
    double? umidadeAr,
    double? umidadeSolo,
    double? luminosidade,
    bool? irrigacaoAtiva,
    bool? ventilacaoAtiva,
    bool? luzAtiva,
  }) {
    return EstufaModel(
      temperatura: temperatura ?? this.temperatura,
      umidadeAr: umidadeAr ?? this.umidadeAr,
      umidadeSolo: umidadeSolo ?? this.umidadeSolo,
      luminosidade: luminosidade ?? this.luminosidade,
      irrigacaoAtiva: irrigacaoAtiva ?? this.irrigacaoAtiva,
      ventilacaoAtiva: ventilacaoAtiva ?? this.ventilacaoAtiva,
      luzAtiva: luzAtiva ?? this.luzAtiva,
    );
  }
}