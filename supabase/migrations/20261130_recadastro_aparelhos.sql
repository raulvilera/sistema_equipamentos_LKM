-- Recadastro de todos os aparelhos (30/11/2026)
-- 1) Cópia dos 247 aparelhos de 2025 (pode ser apagada quando não for mais útil)
create table if not exists public.aparelhos_backup_20261130 as select * from public.aparelhos;
alter table public.aparelhos_backup_20261130 enable row level security;

-- 2) Abas antigas do sistema (com a lista fixa de 2025) reenviavam os aparelhos apagados.
--    O gatilho ignora a volta de um aparelho idêntico ao da cópia (mesmo código, série e data).
create or replace function public.ignorar_aparelho_antigo()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if exists (
    select 1 from public.aparelhos_backup_20261130 b
    where b.id = new.id
      and coalesce(b.serial,'') = coalesce(new.serial,'')
      and b.data_registro is not distinct from new.data_registro
  ) then
    return null;
  end if;
  return new;
end $$;
drop trigger if exists ignorar_aparelho_antigo on public.aparelhos;
create trigger ignorar_aparelho_antigo before insert on public.aparelhos
for each row execute function public.ignorar_aparelho_antigo();
revoke execute on function public.ignorar_aparelho_antigo() from public, anon, authenticated;

-- 3) Lista zerada para o recadastro pela leitura das etiquetas
delete from public.aparelhos;
