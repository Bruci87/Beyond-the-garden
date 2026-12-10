-- Miniestufa Inteligente — esquema Supabase
-- Rode no SQL Editor do painel do Supabase.
--
-- Uma linha por estufa. O app escreve comandos/limites; o ESP32 escreve
-- telemetria e o estado real dos atuadores. Como PATCH só altera as colunas
-- enviadas, os dois lados não sobrescrevem um ao outro.

create table if not exists public.estufa (
  id                       text primary key,

  -- Modo / perfil
  modo_operacao            text    not null default 'manual'
                           check (modo_operacao in ('manual', 'automatico')),
  perfil_ativo             text,

  -- Telemetria (escrita pelo ESP32)
  temperatura_atual        real,
  umidade_ar_atual         real,
  umidade_solo_atual       real,
  luminosidade_atual       real,

  -- Atuadores
  bomba                    boolean not null default false,
  cooler                   boolean not null default false,
  angulo_janela            smallint not null default 0
                           check (angulo_janela between 0 and 180),

  -- Funções especiais
  irrigacao_rapida         boolean not null default false,
  ventilacao_maxima        boolean not null default false,
  modo_economico           boolean not null default false,

  -- Limites do modo automático
  limite_umidade_solo_min  real not null default 50,
  limite_temperatura_max   real not null default 28,

  -- Alertas (escritos pelo ESP32)
  alerta_reservatorio_vazio boolean not null default false,
  falha_sensor              boolean not null default false,

  ultima_atualizacao       timestamptz not null default now()
);

insert into public.estufa (id) values ('miniestufa_01')
on conflict (id) do nothing;

-- Marca a hora da última telemetria do ESP32. Só dispara quando a escrita
-- inclui colunas de sensores, então comandos do app não contam como "online".
create or replace function public.estufa_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.ultima_atualizacao := now();
  return new;
end $$;

drop trigger if exists estufa_touch on public.estufa;
create trigger estufa_touch
  before update of temperatura_atual, umidade_ar_atual, umidade_solo_atual, luminosidade_atual
  on public.estufa
  for each row execute function public.estufa_touch();

-- Tempo real para o app
alter publication supabase_realtime add table public.estufa;

-- RLS: protótipo acadêmico, acesso com a anon key (app e ESP32).
-- Em produção, troque por autenticação de usuário / service role no ESP32.
alter table public.estufa enable row level security;

drop policy if exists "estufa_select_anon" on public.estufa;
create policy "estufa_select_anon" on public.estufa
  for select to anon, authenticated using (true);

drop policy if exists "estufa_update_anon" on public.estufa;
create policy "estufa_update_anon" on public.estufa
  for update to anon, authenticated using (true) with check (true);

-- ESP32 (REST / PostgREST), headers: apikey: <ANON_KEY>, Authorization: Bearer <ANON_KEY>
--   Ler comandos:      GET   {URL}/rest/v1/estufa?id=eq.miniestufa_01&select=*
--   Enviar telemetria: PATCH {URL}/rest/v1/estufa?id=eq.miniestufa_01
--                      Content-Type: application/json
--                      {"temperatura_atual":24.5,"umidade_ar_atual":68,
--                       "umidade_solo_atual":54,"luminosidade_atual":1240,
--                       "bomba":false,"cooler":true,"angulo_janela":90}
