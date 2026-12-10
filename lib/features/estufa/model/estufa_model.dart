import 'package:beyondtgarden/core/constants/db_keys.dart';

enum ModoOperacao {
  manual,
  automatico;

  static ModoOperacao fromDb(Object? value) =>
      value == 'automatico' ? ModoOperacao.automatico : ModoOperacao.manual;

  /// Valor gravado na coluna `modo_operacao`.
  String get dbValue => name;
}

/// Espelho da linha da tabela `estufa` no Supabase.
class EstufaModel {
  final String id;
  final ModoOperacao modoOperacao;
  final String perfilAtivo;

  // Sensores (null = ESP32 ainda não enviou leitura)
  final double? temperatura;
  final double? umidadeAr;
  final double? umidadeSolo;
  final double? luminosidade;

  // Atuadores
  final bool bomba;
  final bool cooler;
  final int anguloJanela;

  // Funções especiais
  final bool irrigacaoRapida;
  final bool ventilacaoMaxima;
  final bool modoEconomico;

  // Limites da automação
  final double limiteUmidadeSoloMin;
  final double limiteTemperaturaMax;

  // Alertas
  final bool alertaReservatorioVazio;
  final bool falhaSensor;

  final DateTime? ultimaAtualizacao;

  const EstufaModel({
    required this.id,
    required this.modoOperacao,
    required this.perfilAtivo,
    required this.temperatura,
    required this.umidadeAr,
    required this.umidadeSolo,
    required this.luminosidade,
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
    required this.ultimaAtualizacao,
  });

  bool get isManual => modoOperacao == ModoOperacao.manual;

  bool get temLeituras =>
      temperatura != null ||
      umidadeAr != null ||
      umidadeSolo != null ||
      luminosidade != null;

  static double? _toDouble(Object? v) => v is num ? v.toDouble() : null;

  factory EstufaModel.fromMap(Map<String, dynamic> map) {
    final ultima = map[DbKeys.ultimaAtualizacao];
    return EstufaModel(
      id: map[DbKeys.id] as String? ?? DbKeys.estufaId,
      modoOperacao: ModoOperacao.fromDb(map[DbKeys.modoOperacao]),
      perfilAtivo: map[DbKeys.perfilAtivo] as String? ?? 'Personalizado',
      temperatura: _toDouble(map[DbKeys.temperaturaAtual]),
      umidadeAr: _toDouble(map[DbKeys.umidadeArAtual]),
      umidadeSolo: _toDouble(map[DbKeys.umidadeSoloAtual]),
      luminosidade: _toDouble(map[DbKeys.luminosidadeAtual]),
      bomba: map[DbKeys.bomba] as bool? ?? false,
      cooler: map[DbKeys.cooler] as bool? ?? false,
      anguloJanela:
          ((map[DbKeys.anguloJanela] as num?)?.round() ?? 0).clamp(0, 180),
      irrigacaoRapida: map[DbKeys.irrigacaoRapida] as bool? ?? false,
      ventilacaoMaxima: map[DbKeys.ventilacaoMaxima] as bool? ?? false,
      modoEconomico: map[DbKeys.modoEconomico] as bool? ?? false,
      limiteUmidadeSoloMin: _toDouble(map[DbKeys.limiteUmidadeSoloMin]) ?? 55,
      limiteTemperaturaMax: _toDouble(map[DbKeys.limiteTemperaturaMax]) ?? 26,
      alertaReservatorioVazio:
          map[DbKeys.alertaReservatorioVazio] as bool? ?? false,
      falhaSensor: map[DbKeys.falhaSensor] as bool? ?? false,
      ultimaAtualizacao: ultima is String ? DateTime.tryParse(ultima) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DbKeys.id: id,
      DbKeys.modoOperacao: modoOperacao.dbValue,
      DbKeys.perfilAtivo: perfilAtivo,
      DbKeys.temperaturaAtual: temperatura,
      DbKeys.umidadeArAtual: umidadeAr,
      DbKeys.umidadeSoloAtual: umidadeSolo,
      DbKeys.luminosidadeAtual: luminosidade,
      DbKeys.bomba: bomba,
      DbKeys.cooler: cooler,
      DbKeys.anguloJanela: anguloJanela,
      DbKeys.irrigacaoRapida: irrigacaoRapida,
      DbKeys.ventilacaoMaxima: ventilacaoMaxima,
      DbKeys.modoEconomico: modoEconomico,
      DbKeys.limiteUmidadeSoloMin: limiteUmidadeSoloMin,
      DbKeys.limiteTemperaturaMax: limiteTemperaturaMax,
      DbKeys.alertaReservatorioVazio: alertaReservatorioVazio,
      DbKeys.falhaSensor: falhaSensor,
      DbKeys.ultimaAtualizacao: ultimaAtualizacao?.toIso8601String(),
    };
  }

  /// Aplica alterações parciais (no formato das colunas) sobre este estado.
  EstufaModel aplicar(Map<String, dynamic> alteracoes) =>
      EstufaModel.fromMap({...toMap(), ...alteracoes});
}
