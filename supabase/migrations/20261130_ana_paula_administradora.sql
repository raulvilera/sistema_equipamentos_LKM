-- 30/11/2026: Ana Paula dos Santos como administradora (só registra empréstimos)
insert into public.gestores (email, nome, papel) values ('<e-mail>', 'ANA PAULA DOS SANTOS', 'administrador')
on conflict (email) do update set nome = excluded.nome, papel = excluded.papel;
