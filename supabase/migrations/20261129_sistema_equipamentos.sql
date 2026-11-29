-- Estrutura criada no projeto Supabase dgdashmtdudlhqbpkupu em 29/11/2026
-- (já aplicada; arquivo guardado só como documentação/backup).
-- A carga inicial dos 247 aparelhos foi feita a partir da lista EQUIPAMENTOS do index.html.

create table public.aparelhos (
  id text primary key, tipo text not null, serial text,
  status text not null default 'Disponível' check (status in ('Disponível','Em uso','Manutenção','Com avarias','Desuso')),
  local text, data_registro date,
  atualizado_em timestamptz not null default now(),
  atualizado_por text default (auth.jwt() ->> 'email')
);
create index aparelhos_tipo_idx on public.aparelhos (tipo);

create table public.registros (
  id bigint primary key, professor text not null, email_professor text, turma text, sala text,
  data_retirada date, hora_retirada text, data_entrega date, hora_entrega text,
  codigo_registro text, registrante text, observacao text,
  equipamentos jsonb not null default '[]'::jsonb, qtd_devolvida integer not null default 0,
  status text not null default 'Não entregue',
  criado_em timestamptz not null default now(), atualizado_em timestamptz not null default now(),
  criado_por uuid default auth.uid(), criado_por_email text default (auth.jwt() ->> 'email')
);
create index registros_abertos_idx on public.registros (data_entrega) where data_entrega is null;

create table public.movimentacoes (
  id bigint generated always as identity primary key, criado_em timestamptz not null default now(),
  aparelho_id text not null, acao text not null check (acao in ('Retirada','Devolução')),
  registro_id bigint references public.registros(id) on delete set null,
  professor text, turma text,
  usuario_id uuid default auth.uid(), usuario_email text default (auth.jwt() ->> 'email')
);
create index movimentacoes_aparelho_idx on public.movimentacoes (aparelho_id, criado_em desc);
create index movimentacoes_registro_idx on public.movimentacoes (registro_id);

create or replace function public.set_atualizado_em() returns trigger language plpgsql set search_path = '' as $$
begin new.atualizado_em := now(); return new; end $$;
create or replace function public.set_aparelho_atualizado() returns trigger language plpgsql set search_path = '' as $$
begin new.atualizado_em := now(); new.atualizado_por := coalesce(auth.jwt() ->> 'email', new.atualizado_por); return new; end $$;
create trigger aparelhos_atualizado before update on public.aparelhos for each row execute function public.set_aparelho_atualizado();
create trigger registros_atualizado before update on public.registros for each row execute function public.set_atualizado_em();
revoke execute on function public.set_aparelho_atualizado() from public, anon, authenticated;
revoke execute on function public.set_atualizado_em() from public, anon, authenticated;

alter table public.aparelhos enable row level security;
alter table public.registros enable row level security;
alter table public.movimentacoes enable row level security;
create policy "logados leem aparelhos" on public.aparelhos for select to authenticated using (true);
create policy "logados cadastram aparelhos" on public.aparelhos for insert to authenticated with check (true);
create policy "logados atualizam aparelhos" on public.aparelhos for update to authenticated using (true) with check (true);
create policy "logados leem registros" on public.registros for select to authenticated using (true);
create policy "logados criam registros" on public.registros for insert to authenticated with check (true);
create policy "logados atualizam registros" on public.registros for update to authenticated using (true) with check (true);
create policy "logados excluem registros" on public.registros for delete to authenticated using (true);
create policy "logados leem movimentacoes" on public.movimentacoes for select to authenticated using (true);
create policy "logados gravam movimentacoes" on public.movimentacoes for insert to authenticated with check (true);
grant select, insert, update on public.aparelhos to authenticated;
grant select, insert, update, delete on public.registros to authenticated;
grant select, insert on public.movimentacoes to authenticated;
alter publication supabase_realtime add table public.aparelhos, public.registros;

-- 29/11/2026: observações dos aparelhos (avarias etc.)
alter table public.aparelhos add column if not exists observacoes text;

-- 29/11/2026: histórico de avarias, manutenção e baixas
alter table public.movimentacoes add column if not exists observacao text;
alter table public.movimentacoes drop constraint if exists movimentacoes_acao_check;
alter table public.movimentacoes add constraint movimentacoes_acao_check
  check (acao in ('Retirada','Devolução','Avaria','Manutenção','Baixa','Liberado'));
