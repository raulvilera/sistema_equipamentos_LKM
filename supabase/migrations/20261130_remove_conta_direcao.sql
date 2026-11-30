-- 30/11/2026: a conta compartilhada direcaolkm@gmail.com deixa de acessar o sistema.
-- Cada pessoa entra com o próprio e-mail. (O e-mail continua como remetente no Brevo/SMTP.)
delete from public.gestores where email = 'direcaolkm@gmail.com';
delete from public.professores where email = 'direcaolkm@gmail.com';
delete from auth.users where lower(email) = 'direcaolkm@gmail.com';
