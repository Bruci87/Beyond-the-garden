# Miniestufa Inteligente IoT — Beyond-the-garden

Aplicativo móvel em **Flutter** para monitoramento e controle remoto de uma miniestufa conectada via **ESP32** e **Supabase** em tempo real.

## Funcionalidades principais

* **Dashboard em tempo real:** exibe temperatura, umidade do ar, umidade do solo, luminosidade e estado dos atuadores
* **Controle manual:** alterna entre modos manual e automático, aciona bomba d'água e cooler, e ajusta a janela (0° a 180°) via *slider*
* **Funções especiais:** Irrigação Rápida, Ventilação Máxima e Modo Econômico/Noturno
* **Comando por voz:** converte voz em texto para disparar ações rápidas (ex.: ligar/desligar bomba, abrir janela, trocar modo)
* **Perfis e automação:** permite escolher perfis de cultivo ou definir limites de temperatura e umidade do solo para operação autônoma

## Arquitetura

O app lê os dados enviados pelo **ESP32** e escreve comandos e parâmetros no **Supabase** (tabela `estufa`, linha `miniestufa_01`), mantendo a estufa operando localmente mesmo se a conexão cair. O código segue o padrão **MVVM** (`model` / `data` / `viewmodel` / `view` em `lib/features/`).

## Como rodar

1. Copie `supabase.env.example.json` para `supabase.env.json` e preencha a URL e a chave anon do projeto (o arquivo real fica fora do git).
2. Instale as dependências: `flutter pub get`
3. Rode passando as credenciais:

   ```bash
   flutter run --dart-define-from-file=supabase.env.json
   ```

   No Android Studio, adicione `--dart-define-from-file=supabase.env.json` em *Run → Edit Configurations → Additional run args*.

4. Testes: `flutter test`

## Configuração do Supabase

Rode `supabase/setup.sql` no SQL Editor do painel. Ele ativa o Realtime na tabela `estufa` (necessário para o painel atualizar ao vivo), adiciona validações e configura o RLS.

### Colunas da tabela `estufa`

| Quem escreve | Colunas |
|---|---|
| ESP32 | `temperatura_atual`, `umidade_ar_atual`, `umidade_solo_atual`, `luminosidade_atual`, `alerta_reservatorio_vazio`, `falha_sensor`, `ultima_atualizacao` |
| App | `modo_operacao` (`manual`/`automatico`), `perfil_ativo`, `bomba`, `cooler`, `angulo_janela` (0–180), `irrigacao_rapida`, `ventilacao_maxima`, `modo_economico`, `limite_umidade_solo_min`, `limite_temperatura_max` |

O app considera o ESP32 *sem resposta* quando `ultima_atualizacao` tem mais de 2 minutos.
