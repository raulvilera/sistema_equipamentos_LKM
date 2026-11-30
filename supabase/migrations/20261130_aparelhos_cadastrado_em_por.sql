-- Data/hora e autor do cadastro de cada aparelho (não mudam em edições)
alter table public.aparelhos add column if not exists cadastrado_em timestamptz not null default now();
alter table public.aparelhos add column if not exists cadastrado_por text;
update public.aparelhos set cadastrado_em = atualizado_em, cadastrado_por = atualizado_por where cadastrado_por is null;

create or replace function public.aparelhos_marcar_cadastro()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.cadastrado_em := now();
    new.cadastrado_por := coalesce(nullif(auth.jwt() ->> 'email', ''), new.cadastrado_por);
  else
    new.cadastrado_em := old.cadastrado_em;
    new.cadastrado_por := old.cadastrado_por;
  end if;
  return new;
end $$;
revoke execute on function public.aparelhos_marcar_cadastro() from public, anon, authenticated;
drop trigger if exists aparelhos_marcar_cadastro on public.aparelhos;
create trigger aparelhos_marcar_cadastro before insert or update on public.aparelhos
  for each row execute function public.aparelhos_marcar_cadastro();
