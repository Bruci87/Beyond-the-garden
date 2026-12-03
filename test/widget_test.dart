import 'package:flutter_test/flutter_test.dart';
import 'package:beyondtgarden/features/estufa/viewmodel/comando_voz.dart';

AcaoVoz? acao(String texto) => InterpretadorComandoVoz.interpretar(texto)?.acao;

void main() {
  group('InterpretadorComandoVoz', () {
    test('bomba: ligar e desligar (desligar contém "ligar")', () {
      expect(acao('Ligar bomba'), AcaoVoz.ligarBomba);
      expect(acao('liga a bomba'), AcaoVoz.ligarBomba);
      expect(acao('Desligar bomba'), AcaoVoz.desligarBomba);
      expect(acao('desliga a bomba de água'), AcaoVoz.desligarBomba);
    });

    test('cooler e ventilação máxima são comandos diferentes', () {
      expect(acao('ligar cooler'), AcaoVoz.ligarCooler);
      expect(acao('desligar o cooler'), AcaoVoz.desligarCooler);
      expect(acao('Ativar ventilação'), AcaoVoz.ativarVentilacao);
      expect(acao('desativar ventilação'), AcaoVoz.desativarVentilacao);
    });

    test('janela', () {
      expect(acao('Abrir janela'), AcaoVoz.abrirJanela);
      expect(acao('fecha a janela'), AcaoVoz.fecharJanela);
      expect(acao('janela'), isNull);
    });

    test('funções especiais e modos, com ou sem acento', () {
      expect(acao('Irrigação rápida'), AcaoVoz.irrigacaoRapida);
      expect(acao('pulso de agua'), AcaoVoz.irrigacaoRapida);
      expect(acao('Modo econômico'), AcaoVoz.ativarModoEconomico);
      expect(acao('desativar modo noturno'), AcaoVoz.desativarModoEconomico);
      expect(acao('Modo automático'), AcaoVoz.modoAutomatico);
      expect(acao('modo automatico'), AcaoVoz.modoAutomatico);
      expect(acao('Modo manual'), AcaoVoz.modoManual);
    });

    test('comandos manuais exigem modo manual', () {
      expect(InterpretadorComandoVoz.interpretar('ligar bomba')!.exigeModoManual, isTrue);
      expect(InterpretadorComandoVoz.interpretar('irrigação rápida')!.exigeModoManual, isFalse);
    });

    test('texto desconhecido retorna null', () {
      expect(acao('bom dia'), isNull);
    });

    test('todos os exemplos da tela são reconhecidos', () {
      for (final exemplo in InterpretadorComandoVoz.exemplos) {
        expect(acao(exemplo), isNotNull, reason: exemplo);
      }
    });
  });
}
