-- 30/11/2026: a conta compartilhada <e-mail da direção> deixa de acessar o sistema.
-- Cada pessoa entra com o próprio e-mail. (O e-mail continua como remetente no Brevo/SMTP.)
delete from public.gestores where email = '<e-mail da direção>';
delete from public.professores where email = '<e-mail da direção>';
delete from auth.users where lower(email) = '<e-mail da direção>';
