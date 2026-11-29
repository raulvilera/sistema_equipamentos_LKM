-- Agendamentos de aparelhos (aplicado em 29/11/2026 no projeto dgdashmtdudlhqbpkupu)
-- Professores (80, carregados da lista teacherEmails do index.html) e gestores (direcaolkm@gmail.com).
-- Resumo da estrutura; o SQL completo foi aplicado pelas migrações
-- "agendamentos_professores_gestores" e "carga_professores" (ver Supabase > Database > Migrations).

-- Tabelas
--   professores(email pk, nome)            -> quem pode criar senha (autocadastro restrito)
--   gestores(email pk, nome)               -> acesso completo
--   agendamentos(id, professor_email, professor_nome, data, periodo Manhã/Tarde/Noite,
--                aulas smallint[] 1..9, turma, sala, tipo, quantidade, observacao,
--                status Solicitado/Separado/Retirado/Concluído/Cancelado,
--                aparelhos jsonb [{id,type,serial}], registro_id -> registros, criado_em, atualizado_em)
--   aparelhos.status ganhou 'Reservado'

-- Funções
--   is_gestor(), meu_perfil(), email_autorizado(email) [anon], cancelar_agendamento(id)
--   verificar_email_autorizado() -> trigger BEFORE INSERT em auth.users (só e-mails das listas)
--   verificar_capacidade()       -> trigger em agendamentos (não agenda mais que o disponível
--                                   no mesmo dia/período/aulas/tipo)

-- Permissões (RLS)
--   aparelhos:     todos logados leem; só gestor cadastra/altera
--   registros:     gestor tudo; professor lê só os seus (email_professor)
--   movimentacoes: só gestor
--   agendamentos:  todos logados leem (calendário); professor cria só para si (status Solicitado);
--                  gestor altera/exclui; professor cancela pela função cancelar_agendamento
--   professores:   logados leem; gestor altera.  gestores: só gestor lê.

-- Para incluir outro gestor (ex.: quem faz as retiradas):
--   insert into public.gestores (email, nome) values ('email@exemplo.com', 'Nome');
-- Para incluir um professor novo:
--   insert into public.professores (email, nome) values ('nome@prof.educacao.sp.gov.br', 'NOME COMPLETO');

-- 29/11/2026: papel de desenvolvedor (acesso total + "Ver como" no site)
--   alter table public.gestores add column papel text not null default 'gestor' check (papel in ('gestor','desenvolvedor'));
--   desenvolvedor: vilera@prof.educacao.sp.gov.br, raulvilera@gmail.com
--   gestoras CGP: erineidearagao@prof/professor.educacao.sp.gov.br, patriciag@prof/professor.educacao.sp.gov.br
--   meu_perfil() passou a devolver o papel da tabela gestores
