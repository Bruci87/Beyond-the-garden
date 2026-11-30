class FirebaseKeys {
  FirebaseKeys._();

  // Coleção e documento principal da estufa
  static const String estufaCollection = 'estufa';
  static const String estufaDocId = 'miniestufa_01';

  // Modo de operação e perfil ativo
  static const String modoOperacao = 'modoOperacao'; // 'manual' | 'automatico'
  static const String perfilAtivo = 'perfilAtivo';

  // Telemetria (sensores)
  static const String temperaturaAtual = 'temperaturaAtual';
  static const String umidadeArAtual = 'umidadeArAtual';
  static const String umidadeSoloAtual = 'umidadeSoloAtual';
  static const String luminosidadeAtual = 'luminosidadeAtual';

  // Atuadores (controle manual)
  static const String bomba = 'bomba';
  static const String cooler = 'cooler';
  static const String anguloJanela = 'anguloJanela'; // 0 a 180

  // Funções especiais
  static const String irrigacaoRapida = 'irrigacaoRapida';
  static const String ventilacaoMaxima = 'ventilacaoMaxima';
  static const String modoEconomico = 'modoEconomico';

  // Parâmetros / limites da automação
  static const String limiteUmidadeSoloMin = 'limiteUmidadeSoloMin';
  static const String limiteTemperaturaMax = 'limiteTemperaturaMax';
  static const String ultimaAtualizacao = 'ultimaAtualizacao';
}