import 'package:flutter/material.dart';

/// Preset de perfil de cultivo. Os presets ficam no app; no banco são
/// gravados apenas o nome (`perfil_ativo`) e os dois limites da automação.
class PerfilCultivoPreset {
  static const String idPersonalizado = 'personalizado';

  final String id;
  final String nome;
  final IconData icon;
  final int umidadeSoloMin;
  final int temperaturaMax;

  const PerfilCultivoPreset({
    required this.id,
    required this.nome,
    required this.icon,
    required this.umidadeSoloMin,
    required this.temperaturaMax,
  });

  bool get isPersonalizado => id == idPersonalizado;

  String get resumo => 'Solo ≥ $umidadeSoloMin% • Temp ≤ $temperaturaMax°C';

  PerfilCultivoPreset copyWith({int? umidadeSoloMin, int? temperaturaMax}) {
    return PerfilCultivoPreset(
      id: id,
      nome: nome,
      icon: icon,
      umidadeSoloMin: umidadeSoloMin ?? this.umidadeSoloMin,
      temperaturaMax: temperaturaMax ?? this.temperaturaMax,
    );
  }

  static const List<PerfilCultivoPreset> padroes = [
    PerfilCultivoPreset(
      id: 'hortalicas',
      nome: 'Hortaliças',
      icon: Icons.eco,
      umidadeSoloMin: 55,
      temperaturaMax: 26,
    ),
    PerfilCultivoPreset(
      id: 'suculentas',
      nome: 'Suculentas',
      icon: Icons.wb_sunny,
      umidadeSoloMin: 25,
      temperaturaMax: 32,
    ),
    PerfilCultivoPreset(
      id: 'mudas',
      nome: 'Mudas',
      icon: Icons.spa,
      umidadeSoloMin: 70,
      temperaturaMax: 24,
    ),
    PerfilCultivoPreset(
      id: idPersonalizado,
      nome: 'Personalizado',
      icon: Icons.tune,
      umidadeSoloMin: 50,
      temperaturaMax: 27,
    ),
  ];
}

/// Faixas aceitas pelos sliders da tela de perfil.
class LimitesAutomacao {
  LimitesAutomacao._();

  static const double umidadeSoloMin = 15;
  static const double umidadeSoloMax = 85;
  static const double temperaturaMin = 18;
  static const double temperaturaMax = 38;
}
