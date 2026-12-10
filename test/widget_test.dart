import 'package:flutter_test/flutter_test.dart';

import 'package:beyondtgarden/core/constants/db_keys.dart';
import 'package:beyondtgarden/core/services/voice_command_parser.dart';
import 'package:beyondtgarden/features/estufa/model/estufa_model.dart';

void main() {
  group('EstufaModel', () {
    // Linha real lida da tabela `estufa` no Supabase.
    final linha = <String, dynamic>{
      'id': 'miniestufa_01',
      'modo_operacao': 'manual',
      'perfil_ativo': 'Personalizado',
      'temperatura_atual': null,
      'umidade_ar_atual': null,
      'umidade_solo_atual': null,
      'luminosidade_atual': null,
      'bomba': false,
      'cooler': false,
      'angulo_janela': 0,
      'irrigacao_rapida': false,
      'ventilacao_maxima': false,
      'modo_economico': false,
      'limite_umidade_solo_min': 70,
      'limite_temperatura_max': 19,
      'alerta_reservatorio_vazio': false,
      'falha_sensor': false,
      'ultima_atualizacao': '2026-12-03T19:52:26.759316+00:00',
    };

    test('lê a linha do banco', () {
      final e = EstufaModel.fromMap(linha);
      expect(e.id, 'miniestufa_01');
      expect(e.modoOperacao, ModoOperacao.manual);
      expect(e.temperatura, isNull);
      expect(e.temLeituras, isFalse);
      expect(e.limiteUmidadeSoloMin, 70);
      expect(e.limiteTemperaturaMax, 19);
      expect(e.ultimaAtualizacao, DateTime.utc(2026, 12, 3, 19, 52, 26, 759, 316));
    });

    test('aceita inteiros nas colunas numéricas', () {
      final e = EstufaModel.fromMap({...linha, 'temperatura_atual': 25});
      expect(e.temperatura, 25.0);
    });

    test('aplicar altera só as colunas informadas', () {
      final e = EstufaModel.fromMap(linha)
          .aplicar({DbKeys.bomba: true, DbKeys.anguloJanela: 90});
      expect(e.bomba, isTrue);
      expect(e.anguloJanela, 90);
      expect(e.cooler, isFalse);
      expect(e.perfilAtivo, 'Personalizado');
    });

    test('limita o ângulo da janela entre 0 e 180', () {
      expect(EstufaModel.fromMap({...linha, 'angulo_janela': 250}).anguloJanela,
          180);
    });
  });

  group('VoiceCommandParser', () {
    Map<String, dynamic>? alt(String t) =>
        VoiceCommandParser.interpretar(t)?.alteracoes;

    test('bomba', () {
      expect(alt('Ligar bomba'), {DbKeys.bomba: true});
      expect(alt('desligar a bomba'), {DbKeys.bomba: false});
      expect(VoiceCommandParser.interpretar('ligar bomba')!.exigeModoManual,
          isTrue);
    });

    test('cooler / ventilação', () {
      expect(alt('Ativar ventilação'), {DbKeys.cooler: true});
      expect(alt('desativar ventilação'), {DbKeys.cooler: false});
      expect(alt('ligar o cooler'), {DbKeys.cooler: true});
    });

    test('janela', () {
      expect(alt('Abrir janela'), {DbKeys.anguloJanela: 180});
      expect(alt('fechar a janela'), {DbKeys.anguloJanela: 0});
      expect(alt('janela em 45 graus'), {DbKeys.anguloJanela: 45});
      expect(alt('janela pela metade'), {DbKeys.anguloJanela: 90});
    });

    test('modo de operação', () {
      expect(alt('Modo automático'), {DbKeys.modoOperacao: 'automatico'});
      expect(alt('modo manual'), {DbKeys.modoOperacao: 'manual'});
    });

    test('funções especiais têm prioridade', () {
      expect(alt('ativar irrigação rápida'), {DbKeys.irrigacaoRapida: true});
      expect(alt('ventilação máxima'), {DbKeys.ventilacaoMaxima: true});
      expect(alt('desligar modo noturno'), {DbKeys.modoEconomico: false});
    });

    test('texto desconhecido', () {
      expect(VoiceCommandParser.interpretar('qual a previsão do tempo'),
          isNull);
      expect(VoiceCommandParser.interpretar(''), isNull);
    });
  });
}
