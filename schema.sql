-- GL Pharma Financeiro Medicamentos — estrutura do banco (Supabase / Postgres)
-- Uma tabela de documentos, no mesmo formato da página atual:
--   col = lancamentos | lembretes | trabalhadoras | diarias | config
--   id  = identificador do documento
--   data = campos do documento (JSON)

create table if not exists public.docs (
  col text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

-- Quem pode alterar dados (as demais pessoas com login só visualizam)
create table if not exists public.editores (
  email text primary key
);

alter table public.docs enable row level security;
alter table public.editores enable row level security;

-- Qualquer pessoa com login (Taynara, funcionária, sócios) vê os dados
drop policy if exists "ler docs" on public.docs;
create policy "ler docs" on public.docs for select to authenticated using (true);

-- Só quem está em editores grava, altera ou exclui
drop policy if exists "gravar docs" on public.docs;
create policy "gravar docs" on public.docs for insert to authenticated
  with check (exists (select 1 from public.editores e where e.email = auth.jwt()->>'email'));
drop policy if exists "alterar docs" on public.docs;
create policy "alterar docs" on public.docs for update to authenticated
  using (exists (select 1 from public.editores e where e.email = auth.jwt()->>'email'))
  with check (exists (select 1 from public.editores e where e.email = auth.jwt()->>'email'));
drop policy if exists "excluir docs" on public.docs;
create policy "excluir docs" on public.docs for delete to authenticated
  using (exists (select 1 from public.editores e where e.email = auth.jwt()->>'email'));

drop policy if exists "ver editores" on public.editores;
create policy "ver editores" on public.editores for select to authenticated using (true);

-- Atualização ao vivo entre aparelhos
alter publication supabase_realtime add table public.docs;
alter table public.docs replica identity full;
