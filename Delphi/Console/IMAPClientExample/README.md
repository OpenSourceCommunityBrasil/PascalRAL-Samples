# IMAPClientExample

Ler uma caixa de e-mail por IMAP com o `TRALIMAPClient`: abrir uma pasta, buscar mensagens, marcá-las e movê-las, sem tirá-las do servidor. Use quando a sua aplicação precisa ler uma caixa (por exemplo, processar o que chega num endereço de pedidos) e guardar o histórico no servidor; para só baixar e apagar, veja o [POP3ClientExample](../POP3ClientExample).

**Rode o [MailboxServerExample](../MailboxServerExample) antes**: este programa se conecta a ele (`RAL_IMAP_HOST` e `RAL_IMAP_PORT`, padrão `127.0.0.1:1143`; `RAL_IMAP_USER` e `RAL_IMAP_PASSWORD`, padrão `ana` e `secret`; o usuário diferencia maiúsculas de minúsculas).

## Passo a passo

1. Diga onde está a caixa e quem a lê: `Host`, `Port`, `UserName`, `Password`. `Security := msNone` e `AllowPlainAuthWithoutTLS := True` (login em texto puro) são só para este teste em `127.0.0.1`: o cliente se recusa a mandar a senha sem TLS se a propriedade estiver desligada. Na internet use `msImplicitTLS` (porta 993) ou `msStartTLS` e deixe-a desligada; a OpenSSL, a biblioteca de criptografia, fica ao lado do executável.
2. `Select('INBOX')` conecta, entra e abre a caixa de entrada; `Exists` diz quantas mensagens há.
3. `Search('ALL', UIDs)` traz os UIDs (o número da mensagem que não muda entre sessões) e `FetchMessage` baixa cada uma para um `TRALMailMessage`, sem apagá-la do servidor.
4. `SetFlags` marca a primeira como lida (`\Seen`); `CreateMailbox` e `Move` levam a última para a pasta `Archive`.

Sem o servidor no ar o exemplo diz que não conseguiu ler a caixa e sai com código 0.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Com o `MailboxServerExample` rodando, compile e execute este. Para mudar o servidor: no bash, `RAL_IMAP_PORT=1144 ./programa`; no Windows, `set RAL_IMAP_PORT=1144` antes de executar.

## O que aparece na tela

```
INBOX has 2 message(s)
UID 1 "Welcome" from bob@elsewhere.org: Hello Ana, your mailbox is working.
UID 2 "Via curl" from bob@elsewhere.org: Sent by curl.
Moved UID 2 to Archive; INBOX now has 1
```

A segunda mensagem só existe se você mandou uma pelo SMTP (veja o `curl` no README do servidor). Rodando de novo, a caixa tem só a mensagem restante, já marcada como lida.

## Depois

Guia: [Ler a caixa postal](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixa). Exemplo anterior: [MailboxServerExample](../MailboxServerExample).
