# Miniestufa Inteligente IoT — Beyond-the-garden

Aplicativo móvel em **Flutter** para monitoramento e controle remoto de uma miniestufa conectada via **ESP32** e **Firebase/Supabase** em tempo real[cite: 1, 2].

## Funcionalidades principais

* **Dashboard em tempo real:** exibe temperatura, umidade do ar, umidade do solo, luminosidade e estado dos atuadores
* **Controle manual:** alterna entre modos manual e automático, aciona bomba d'água e cooler, e ajusta a janela (0° a 180°) via *slider*
* **Funções especiais:** Irrigação Rápida, Ventilação Máxima e Modo Econômico/Noturno
* **Comando por voz:** converte voz em texto para disparar ações rápidas (ex.: ligar/desligar bomba, abrir janela, trocar modo)
* **Perfis e automação:** permite escolher perfis de cultivo ou definir limites de temperatura e umidade do solo para operação autônoma[cite: 1, 2, 3, 4]

## Arquitetura

O app lê a telemetria enviada pelo **ESP32** e escreve comandos e parâmetros no **Firebase/Supabase**, mantendo a estufa operando localmente mesmo se a conexão cair[cite: 1, 2]. Usando o modelo MVVM
