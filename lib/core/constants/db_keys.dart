/// Nomes da tabela e colunas no Supabase (ver supabase/schema.sql).
class DbKeys {
  DbKeys._();

  // Tabela e linha da estufa
  static const String estufaTable = 'estufa';
  static const String estufaId = 'miniestufa_01';
  static const String id = 'id';

  // Modo de operação e perfil ativo
  static const String modoOperacao = 'modo_operacao'; // 'manual' | 'automatico'
  static const String perfilAtivo = 'perfil_ativo';

  // Telemetria (sensores)
  static const String temperaturaAtual = 'temperatura_atual';
  static const String umidadeArAtual = 'umidade_ar_atual';
  static const String umidadeSoloAtual = 'umidade_solo_atual';
  static const String luminosidadeAtual = 'luminosidade_atual';

  // Atuadores (controle manual)
  static const String bomba = 'bomba';
  static const String cooler = 'cooler';
  static const String anguloJanela = 'angulo_janela'; // 0 a 180

  // Funções especiais
  static const String irrigacaoRapida = 'irrigacao_rapida';
  static const String ventilacaoMaxima = 'ventilacao_maxima';
  static const String modoEconomico = 'modo_economico';

  // Parâmetros / limites da automação
  static const String limiteUmidadeSoloMin = 'limite_umidade_solo_min';
  static const String limiteTemperaturaMax = 'limite_temperatura_max';

  // Alertas
  static const String alertaReservatorioVazio = 'alerta_reservatorio_vazio';
  static const String falhaSensor = 'falha_sensor';

  static const String ultimaAtualizacao = 'ultima_atualizacao';

  static const String modoManual = 'manual';
  static const String modoAutomatico = 'automatico';
}
