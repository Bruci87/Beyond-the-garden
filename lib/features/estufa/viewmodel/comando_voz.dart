/// Comandos de voz reconhecidos pela miniestufa.
enum AcaoVoz {
  ligarBomba,
  desligarBomba,
  ligarCooler,
  desligarCooler,
  abrirJanela,
  fecharJanela,
  ativarVentilacao,
  desativarVentilacao,
  irrigacaoRapida,
  ativarModoEconomico,
  desativarModoEconomico,
  modoAutomatico,
  modoManual,
}

class ComandoVoz {
  final AcaoVoz acao;
  final String descricao;

  /// Bomba, cooler e janela só podem ser acionados diretamente em modo manual.
  final bool exigeModoManual;

  const ComandoVoz(this.acao, this.descricao, {this.exigeModoManual = false});
}

class InterpretadorComandoVoz {
  InterpretadorComandoVoz._();

  /// Exemplos exibidos na tela (também usados como atalhos de toque).
  static const exemplos = [
    'Ligar bomba',
    'Desligar bomba',
    'Ligar cooler',
    'Desligar cooler',
    'Abrir janela',
    'Fechar janela',
    'Ativar ventilação',
    'Irrigação rápida',
    'Modo econômico',
    'Modo automático',
    'Modo manual',
  ];

  /// Converte o texto falado em um comando, ou `null` se não entender.
  /// A ordem importa: formas negativas ("desligar", "desativar") vêm antes das positivas.
  static ComandoVoz? interpretar(String texto) {
    final t = _normalizar(texto);
    bool tem(List<String> palavras) => palavras.any(t.contains);

    final negar = tem(['desligar', 'desliga', 'desativar', 'desativa', 'parar', 'para ']);

    if (tem(['irrigacao rapida', 'regar', 'rega', 'pulso'])) {
      return const ComandoVoz(AcaoVoz.irrigacaoRapida, 'Irrigação rápida');
    }
    if (tem(['bomba', 'agua'])) {
      return negar
          ? const ComandoVoz(AcaoVoz.desligarBomba, 'Desligar bomba', exigeModoManual: true)
          : tem(['ligar', 'liga', 'ativar', 'ativa', 'acionar'])
              ? const ComandoVoz(AcaoVoz.ligarBomba, 'Ligar bomba', exigeModoManual: true)
              : null;
    }
    if (tem(['ventilacao', 'ventilar', 'resfriar', 'resfriamento'])) {
      return negar
          ? const ComandoVoz(AcaoVoz.desativarVentilacao, 'Desativar ventilação máxima')
          : const ComandoVoz(AcaoVoz.ativarVentilacao, 'Ativar ventilação máxima');
    }
    if (tem(['cooler', 'ventilador', 'ventoinha'])) {
      return negar
          ? const ComandoVoz(AcaoVoz.desligarCooler, 'Desligar cooler', exigeModoManual: true)
          : const ComandoVoz(AcaoVoz.ligarCooler, 'Ligar cooler', exigeModoManual: true);
    }
    if (tem(['janela'])) {
      if (tem(['fechar', 'fecha'])) {
        return const ComandoVoz(AcaoVoz.fecharJanela, 'Fechar janela', exigeModoManual: true);
      }
      if (tem(['abrir', 'abre'])) {
        return const ComandoVoz(AcaoVoz.abrirJanela, 'Abrir janela', exigeModoManual: true);
      }
      return null;
    }
    if (tem(['economico', 'economia', 'noturno', 'noite'])) {
      return negar
          ? const ComandoVoz(AcaoVoz.desativarModoEconomico, 'Desativar modo econômico')
          : const ComandoVoz(AcaoVoz.ativarModoEconomico, 'Ativar modo econômico');
    }
    if (tem(['automatico', 'automatica', 'auto '])) {
      return const ComandoVoz(AcaoVoz.modoAutomatico, 'Modo automático');
    }
    if (tem(['manual'])) {
      return const ComandoVoz(AcaoVoz.modoManual, 'Modo manual');
    }
    return null;
  }

  static String _normalizar(String texto) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final c in texto.toLowerCase().split('')) {
      final i = de.indexOf(c);
      buffer.write(i >= 0 ? para[i] : c);
    }
    return '${buffer.toString().trim()} ';
  }
}
