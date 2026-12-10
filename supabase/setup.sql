-- Configuração recomendada da tabela `estufa` no Supabase.
-- Rode no SQL Editor do painel (Dashboard → SQL Editor). É seguro rodar mais de uma vez.

-- 1) Realtime: o app recebe as mudanças da estufa ao vivo.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'estufa'
  ) then
    alter publication supabase_realtime add table public.estufa;
  end if;
end $$;

-- 2) Validações de dados
alter table public.estufa drop constraint if exists estufa_angulo_janela_check;
alter table public.estufa add constraint estufa_angulo_janela_check
  check (angulo_janela between 0 and 180);

alter table public.estufa drop constraint if exists estufa_modo_operacao_check;
alter table public.estufa add constraint estufa_modo_operacao_check
  check (modo_operacao in ('manual', 'automatico'));

-- 3) RLS: hoje a chave anon pode ler e alterar a tabela.
--    Estas políticas mantêm o app funcionando (ler + atualizar) e bloqueiam
--    INSERT e DELETE pela chave pública.
alter table public.estufa enable row level security;

drop policy if exists "estufa_select_anon" on public.estufa;
create policy "estufa_select_anon" on public.estufa
  for select to anon, authenticated using (true);

drop policy if exists "estufa_update_anon" on public.estufa;
create policy "estufa_update_anon" on public.estufa
  for update to anon, authenticated using (true) with check (true);

-- 4) (Opcional, mais seguro) Restringir quais colunas o app pode alterar.
--    ATENÇÃO: só aplique se o ESP32 usar a chave service_role ou um usuário
--    autenticado; se ele usar a chave anon, isso o impedirá de gravar sensores.
--
-- revoke update on public.estufa from anon;
-- grant update (
--   modo_operacao, perfil_ativo, bomba, cooler, angulo_janela,
--   irrigacao_rapida, ventilacao_maxima, modo_economico,
--   limite_umidade_solo_min, limite_temperatura_max
-- ) on public.estufa to anon;
