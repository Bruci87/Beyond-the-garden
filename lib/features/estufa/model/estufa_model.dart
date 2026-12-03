import 'package:beyondtgarden/core/constants/db_keys.dart';

class EstufaModel {
  final String modoOperacao;
  final String? perfilAtivo;

  final double? temperaturaAtual;
  final double? umidadeArAtual;
  final double? umidadeSoloAtual;
  final double? luminosidadeAtual;

  final bool bomba;
  final bool cooler;
  final int anguloJanela;

  final bool irrigacaoRapida;
  final bool ventilacaoMaxima;
  final bool modoEconomico;

  final double limiteUmidadeSoloMin;
  final double limiteTemperaturaMax;

  final bool alertaReservatorioVazio;
  final bool falhaSensor;

  final DateTime? ultimaAtualizacao;

  const EstufaModel({
    required this.modoOperacao,
    this.perfilAtivo,
    this.temperaturaAtual,
    this.umidadeArAtual,
    this.umidadeSoloAtual,
    this.luminosidadeAtual,
    required this.bomba,
    required this.cooler,
    required this.anguloJanela,
    required this.irrigacaoRapida,
    required this.ventilacaoMaxima,
    required this.modoEconomico,
    required this.limiteUmidadeSoloMin,
    required this.limiteTemperaturaMax,
    required this.alertaReservatorioVazio,
    required this.falhaSensor,
    this.ultimaAtualizacao,
  });

  bool get isManual => modoOperacao == DbKeys.modoManual;
  bool get isAutomatico => modoOperacao == DbKeys.modoAutomatico;

  static double? _toDouble(Object? v) => (v as num?)?.toDouble();

  factory EstufaModel.fromMap(Map<String, dynamic> map) {
    final ts = map[DbKeys.ultimaAtualizacao];
    return EstufaModel(
      modoOperacao: map[DbKeys.modoOperacao] as String? ?? DbKeys.modoManual,
      perfilAtivo: map[DbKeys.perfilAtivo] as String?,
      temperaturaAtual: _toDouble(map[DbKeys.temperaturaAtual]),
      umidadeArAtual: _toDouble(map[DbKeys.umidadeArAtual]),
      umidadeSoloAtual: _toDouble(map[DbKeys.umidadeSoloAtual]),
      luminosidadeAtual: _toDouble(map[DbKeys.luminosidadeAtual]),
      bomba: map[DbKeys.bomba] as bool? ?? false,
      cooler: map[DbKeys.cooler] as bool? ?? false,
      anguloJanela: (map[DbKeys.anguloJanela] as num?)?.toInt() ?? 0,
      irrigacaoRapida: map[DbKeys.irrigacaoRapida] as bool? ?? false,
      ventilacaoMaxima: map[DbKeys.ventilacaoMaxima] as bool? ?? false,
      modoEconomico: map[DbKeys.modoEconomico] as bool? ?? false,
      limiteUmidadeSoloMin: _toDouble(map[DbKeys.limiteUmidadeSoloMin]) ?? 50,
      limiteTemperaturaMax: _toDouble(map[DbKeys.limiteTemperaturaMax]) ?? 28,
      alertaReservatorioVazio:
          map[DbKeys.alertaReservatorioVazio] as bool? ?? false,
      falhaSensor: map[DbKeys.falhaSensor] as bool? ?? false,
      ultimaAtualizacao: ts is String ? DateTime.tryParse(ts) : null,
    );
  }

  EstufaModel copyWith({
    String? modoOperacao,
    bool? bomba,
    bool? cooler,
    int? anguloJanela,
    bool? irrigacaoRapida,
    bool? ventilacaoMaxima,
    bool? modoEconomico,
  }) {
    return EstufaModel(
      modoOperacao: modoOperacao ?? this.modoOperacao,
      perfilAtivo: perfilAtivo,
      temperaturaAtual: temperaturaAtual,
      umidadeArAtual: umidadeArAtual,
      umidadeSoloAtual: umidadeSoloAtual,
      luminosidadeAtual: luminosidadeAtual,
      bomba: bomba ?? this.bomba,
      cooler: cooler ?? this.cooler,
      anguloJanela: anguloJanela ?? this.anguloJanela,
      irrigacaoRapida: irrigacaoRapida ?? this.irrigacaoRapida,
      ventilacaoMaxima: ventilacaoMaxima ?? this.ventilacaoMaxima,
      modoEconomico: modoEconomico ?? this.modoEconomico,
      limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      limiteTemperaturaMax: limiteTemperaturaMax,
      alertaReservatorioVazio: alertaReservatorioVazio,
      falhaSensor: falhaSensor,
      ultimaAtualizacao: ultimaAtualizacao,
    );
  }
}
