import 'package:beyondtgarden/core/constants/db_keys.dart';

/// Comando reconhecido a partir de um texto falado.
class ComandoVoz {
  /// Texto curto para mostrar ao usuário (ex.: "Bomba ligada").
  final String descricao;

  /// Colunas a gravar na tabela `estufa`.
  final Map<String, dynamic> alteracoes;

  /// Atuadores diretos (bomba, cooler, janela) só valem no modo manual.
  final bool exigeModoManual;

  const ComandoVoz({
    required this.descricao,
    required this.alteracoes,
    this.exigeModoManual = false,
  });
}

/// Converte frases em português em comandos para a estufa.
class VoiceCommandParser {
  VoiceCommandParser._();

  static const _negativos = [
    'deslig',
    'desativ',
    'parar',
    'pare ',
    'apag',
    'cancel',
    'encerr',
    'sair',
  ];

  static String normalizar(String texto) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final ch in texto.toLowerCase().split('')) {
      final i = de.indexOf(ch);
      buffer.write(i >= 0 ? para[i] : ch);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static ComandoVoz? interpretar(String texto) {
    final t = ' ${normalizar(texto)} ';
    if (t.trim().isEmpty) return null;

    final desligar = _negativos.any(t.contains);

    // Funções especiais (antes de bomba/cooler, pois contêm palavras parecidas)
    if (t.contains('irrigacao rapida')) {
      return ComandoVoz(
        descricao: 'Irrigação rápida ${desligar ? 'desativada' : 'ativada'}',
        alteracoes: {DbKeys.irrigacaoRapida: !desligar},
      );
    }
    if (t.contains('ventilacao maxima')) {
      return ComandoVoz(
        descricao: 'Ventilação máxima ${desligar ? 'desativada' : 'ativada'}',
        alteracoes: {DbKeys.ventilacaoMaxima: !desligar},
      );
    }
    if (t.contains('economico') || t.contains('noturno')) {
      return ComandoVoz(
        descricao: 'Modo econômico ${desligar ? 'desativado' : 'ativado'}',
        alteracoes: {DbKeys.modoEconomico: !desligar},
      );
    }

    // Modo de operação
    if (t.contains('automatic')) {
      return const ComandoVoz(
        descricao: 'Modo automático ativado',
        alteracoes: {DbKeys.modoOperacao: 'automatico'},
      );
    }
    if (t.contains('manual')) {
      return const ComandoVoz(
        descricao: 'Modo manual ativado',
        alteracoes: {DbKeys.modoOperacao: 'manual'},
      );
    }

    // Janela
    if (t.contains('janela')) {
      final numero = RegExp(r'(\d{1,3})').firstMatch(t);
      int angulo;
      if (numero != null) {
        angulo = int.parse(numero.group(1)!).clamp(0, 180);
      } else if (t.contains('fech') || desligar) {
        angulo = 0;
      } else if (t.contains('meio') || t.contains('metade')) {
        angulo = 90;
      } else {
        angulo = 180;
      }
      final descricao = switch (angulo) {
        0 => 'Janela fechada',
        180 => 'Janela aberta',
        _ => 'Janela em $angulo°',
      };
      return ComandoVoz(
        descricao: descricao,
        alteracoes: {DbKeys.anguloJanela: angulo},
        exigeModoManual: true,
      );
    }

    // Bomba d'água
    if (t.contains('bomba') || t.contains('irrig') || t.contains('regar')) {
      return ComandoVoz(
        descricao: 'Bomba ${desligar ? 'desligada' : 'ligada'}',
        alteracoes: {DbKeys.bomba: !desligar},
        exigeModoManual: true,
      );
    }

    // Cooler / ventilação
    if (t.contains('cooler') ||
        t.contains('ventila') ||
        t.contains('ventilador')) {
      return ComandoVoz(
        descricao: 'Cooler ${desligar ? 'desligado' : 'ligado'}',
        alteracoes: {DbKeys.cooler: !desligar},
        exigeModoManual: true,
      );
    }

    return null;
  }
}
