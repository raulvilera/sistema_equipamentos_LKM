# E-mails do Sistema de Gestão de Equipamentos

Modelos personalizados para os e-mails que o Supabase envia aos professores.

| Arquivo | Onde colar no Supabase | Assunto sugerido |
|---|---|---|
| `confirmar-cadastro.html` | Authentication → Emails → Templates → **Confirm signup** | Confirme seu acesso ao Sistema de Equipamentos |
| `redefinir-senha.html` | Authentication → Emails → Templates → **Reset password** | Crie uma nova senha no Sistema de Equipamentos |

A imagem do cabeçalho (`cabecalho-equipamentos.jpg`) é publicada pelo GitHub Pages em
`https://raulvilera.github.io/sistema_equipamentos_LKM/email/cabecalho-equipamentos.jpg`.
Para trocar por uma foto dos aparelhos da escola, substitua este arquivo mantendo o nome
(tamanho ideal 1200 × 440 px, com o lado esquerdo mais escuro para o texto).

**Pré-requisito:** no plano gratuito, o Supabase só deixa editar os modelos com SMTP próprio
ligado (Authentication → Emails → SMTP Settings).

Variáveis usadas: `{{ .ConfirmationURL }}` (link do botão) e `{{ .Email }}` (e-mail do professor).
