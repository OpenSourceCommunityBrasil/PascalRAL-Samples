# MailboxServerExample

Um pequeno servidor de e-mail: o `TRALSMTPServer` recebe mensagens e as guarda nas caixas postais de um `TRALMailStore` (uma pasta por usuário), e o `TRALIMAPServer` serve essas caixas. IMAP é o protocolo com que os programas de e-mail (Thunderbird, Outlook, o celular) leem a caixa mantendo as mensagens no servidor, com pastas e marcações. Use quando a sua aplicação é dona do e-mail de um domínio. Para o POP3, que só baixa, veja o [POP3ServerExample](../POP3ServerExample).

## Passo a passo

1. Aponte o `TRALMailStore` para uma pasta (`Store.Folder`, aqui `mailboxes` na pasta atual): é o armazenamento das caixas, e ele guarda tudo entre uma execução e outra.
2. Suba o `TRALSMTPServer` (porta 2525 ou `RAL_SMTP_PORT`): `OnRcptTo` aceita só endereços de `example.com` e `OnMessage` entrega uma cópia na caixa do usuário que vem antes do `@`.
3. Suba o `TRALIMAPServer` (porta 1143 ou `RAL_IMAP_PORT`) sobre o mesmo armazenamento, com o usuário `ana` e a senha `secret` (os nomes de usuário diferenciam maiúsculas de minúsculas). Sem TLS, o login em texto puro só vale com `AllowPlainAuthWithoutTLS := True`: é só para este teste local; em uso real preencha `SSL.CertFile`/`KeyFile` e `SSL.Enabled` nos dois servidores (as portas 465 e 993 abrem também) e deixe a propriedade desligada.
4. Para a caixa de `ana` não nascer vazia, o programa entrega uma primeira mensagem com `Store.Deliver`, como o SMTP faria.

O resto de um programa de console está em [ConsoleApplication](../ConsoleApplication).

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Compile e execute; ele fica no ar até Ctrl+C. Em outro terminal, leia a caixa com o [IMAPClientExample](../IMAPClientExample) ou aponte um programa de e-mail para `127.0.0.1:1143` (sem TLS, usuário `ana`). Para mandar uma mensagem pelo SMTP, com o `curl` (no Windows, o `curl.exe` do sistema):

```
curl smtp://127.0.0.1:2525 --mail-from bob@elsewhere.org --mail-rcpt ana@example.com -T mensagem.txt
```

onde `mensagem.txt` tem cabeçalhos `From:`, `To:` e `Subject:`, uma linha em branco e o texto.

## O que aparece na tela

```
SMTP on port 2525, IMAP on port 1143, user ana / password secret, mailboxes in <pasta atual>/mailboxes. Ctrl+C stops it.
smtp: stored a message for ana
```

A segunda linha aparece a cada mensagem recebida pelo SMTP. A pasta `mailboxes` fica onde o programa roda; a cada início entra mais uma mensagem "Welcome" na caixa.

## Depois

Guias: [Servir caixas postais](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixas-servidor) e [Servidor SMTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-servidor). O cliente: [IMAPClientExample](../IMAPClientExample).
