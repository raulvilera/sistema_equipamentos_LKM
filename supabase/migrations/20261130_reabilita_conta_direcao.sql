-- 30/11/2026: direcaolkm@gmail.com volta como gerenciador. Sem senha: a Bruna cria
-- uma senha nova em "Criar minha senha" (confirmação chega na caixa do direcaolkm).
insert into public.gestores (email, nome, papel) values ('direcaolkm@gmail.com', 'Direção LKM', 'gestor')
on conflict (email) do update set nome = excluded.nome, papel = excluded.papel;
