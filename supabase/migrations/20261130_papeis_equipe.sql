-- Papéis da equipe (aplicado em 30/11/2026)
--   desenvolvedor / gestor (= gerenciador): cadastram, editam e excluem aparelhos
--   administrador: só registram empréstimos (retirada, devolução, avaria, agendamentos)
alter table public.gestores drop constraint if exists gestores_papel_check;
alter table public.gestores add constraint gestores_papel_check
  check (papel in ('gestor','desenvolvedor','administrador'));

create or replace function public.pode_gerenciar()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.gestores g
                 where g.email = lower(coalesce(auth.jwt() ->> 'email', ''))
                   and g.papel in ('gestor','desenvolvedor'));
$$;
grant execute on function public.pode_gerenciar() to authenticated;

grant delete on public.aparelhos to authenticated;
drop policy if exists "gerenciador exclui aparelhos" on public.aparelhos;
create policy "gerenciador exclui aparelhos" on public.aparelhos
  for delete to authenticated using (public.pode_gerenciar());

-- Administrador: muda só status e observações de aparelhos já cadastrados
create or replace function public.restringir_administrador_aparelhos()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if coalesce(auth.jwt() ->> 'email', '') = '' or public.pode_gerenciar() then
    return new;
  end if;
  if tg_op = 'INSERT' then
    if not exists (select 1 from public.aparelhos a where a.id = new.id) then
      raise exception 'Somente gerenciadores podem cadastrar aparelhos.' using errcode = '42501';
    end if;
    return new;
  end if;
  if new.id is distinct from old.id or new.tipo is distinct from old.tipo
     or new.serial is distinct from old.serial or new.local is distinct from old.local
     or new.data_registro is distinct from old.data_registro then
    raise exception 'Somente gerenciadores podem editar os dados do aparelho.' using errcode = '42501';
  end if;
  return new;
end $$;
revoke execute on function public.restringir_administrador_aparelhos() from public, anon, authenticated;
drop trigger if exists restringir_administrador on public.aparelhos;
create trigger restringir_administrador before insert or update on public.aparelhos
  for each row execute function public.restringir_administrador_aparelhos();

drop policy if exists "gestor gerencia professores" on public.professores;
create policy "gerenciador gerencia professores" on public.professores
  for all to authenticated using (public.pode_gerenciar()) with check (public.pode_gerenciar());

insert into public.gestores (email, nome, papel) values
  ('juarezgomes@prof.educacao.sp.gov.br', 'JUAREZ GOMES DE MAGALHAES FILHO', 'gestor'),
  ('proati.923357@aluno.educacao.sp.gov.br', 'BRUNA (PROATI)', 'gestor'),
  ('regianecurti@prof.educacao.sp.gov.br', 'REGIANE CURTI DE SOUZA OLIVEIRA', 'administrador')
on conflict (email) do update set nome = excluded.nome, papel = excluded.papel;
update public.gestores set papel = 'administrador'
  where email in ('erineidearagao@prof.educacao.sp.gov.br','erineidearagao@professor.educacao.sp.gov.br',
                  'patriciag@prof.educacao.sp.gov.br','patriciag@professor.educacao.sp.gov.br');
