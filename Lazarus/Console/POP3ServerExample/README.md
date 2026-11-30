# POP3ServerExample

Uma caixa de correio servida por POP3. O `TRALMailStore` guarda as mensagens numa pasta (uma pasta por usuário, um arquivo por mensagem) e o `TRALPOP3Server` entrega essas mensagens a qualquer cliente POP3. Use quando a sua aplicação guarda e-mail (por exemplo, o que um `TRALSMTPServer` recebe) e quer que programas de e-mail o baixem.

## Passo a passo

1. Aponte o `TRALMailStore` para uma pasta (`Store.Folder`): é o armazenamento das caixas.
2. Ponha uma mensagem na caixa de entrada de `ana` com `Store.Deliver` (em um servidor de verdade quem faz isso é o `OnMessage` do servidor SMTP).
3. Ligue o `TRALPOP3Server` ao armazenamento (`POP3.Store`), cadastre o usuário (`Users.Add('ana=secret')`) e escolha a porta (1110, ou `RAL_POP3_PORT`). Sem TLS, o login em texto puro só vale com `AllowPlainAuthWithoutTLS := True`, que é só para esta demonstração.
4. `POP3.Active := True` e o servidor fica escutando até você apertar Ctrl+C.

O resto de um programa de console está em `ConsoleApplication`. Sem TLS o exemplo não precisa de OpenSSL; em uso real preencha `POP3.SSL.CertFile`/`KeyFile` e `SSL.Enabled` (a porta 995 abre também).

## Como rodar

Pacotes: `RALModuleMailPackage`, `RALNetPackage` e `PascalRAL`. Compile e execute; deixe rodando e abra o `POP3ClientExample` em outro terminal. A cada execução entra mais uma mensagem na caixa de `ana` (a pasta `mailboxes` é criada ao lado de onde o programa roda).

## O que aparece na tela

```
POP3 server on port 1110, user ana / password secret, store in <pasta atual>/mailboxes. Ctrl+C stops it.
```

## Depois

Guia: [Servir caixas postais](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixas-servidor). Próximo exemplo: `POP3ClientExample`, que baixa essa mensagem.
