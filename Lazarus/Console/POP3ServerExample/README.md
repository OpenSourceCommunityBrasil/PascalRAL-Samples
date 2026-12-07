# POP3ServerExample

Uma caixa de correio servida por POP3. O `TRALMailStore` guarda as mensagens numa pasta (uma pasta por usuário, um arquivo por mensagem) e o `TRALPOP3Server` entrega essas mensagens a qualquer cliente POP3. POP3 é o protocolo antigo e simples com que programas de e-mail baixam as mensagens de uma caixa. Use quando a sua aplicação guarda e-mail (por exemplo, o que um `TRALSMTPServer`, o servidor SMTP que recebe e-mail, entrega) e quer que programas de e-mail o baixem.

## Passo a passo

1. Aponte o `TRALMailStore` para uma pasta (`Store.Folder`): é o armazenamento das caixas.
2. Ponha uma mensagem na caixa de entrada de `ana` com `Store.Deliver` (em um servidor de verdade quem faz isso é o evento `OnMessage` do `TRALSMTPServer`, que dispara quando chega uma mensagem).
3. Ligue o `TRALPOP3Server` ao armazenamento (`POP3.Store`), cadastre o usuário (`Users.Add('ana=secret')`) e escolha a porta (1110, ou `RAL_POP3_PORT`). Sem TLS, o login em texto puro só vale com `AllowPlainAuthWithoutTLS := True`, que é só para esta demonstração.
4. `POP3.Active := True` e o servidor fica escutando até você apertar Ctrl+C.

O resto de um programa de console está em [ConsoleApplication](../ConsoleApplication). TLS é a criptografia da conexão, que no RAL usa a biblioteca OpenSSL (instalada ao lado do executável ou no sistema). Sem TLS o exemplo não precisa de OpenSSL; em uso real ligue um `TRALSSLPlugin` (`CertFile`/`KeyFile`) ao `POP3`. A porta 995 (POP3 sobre TLS) só abre se `POP3.TLSPort` for diferente de zero; no código do exemplo ele é 0, então só a porta 1110 escuta.

## Como rodar

Pacotes: `RALModuleMailPackage`, `RALNetPackage` e `PascalRAL`. Compile e execute; deixe rodando e abra o [POP3ClientExample](../POP3ClientExample) em outro terminal. A cada execução entra mais uma mensagem na caixa de `ana` (a pasta `mailboxes` é criada ao lado de onde o programa roda).

## O que aparece na tela

```
POP3 server on port 1110, user ana / password secret, store in <pasta atual>/mailboxes. Ctrl+C stops it.
```

## Depois

Guia: [Servir caixas postais](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixas-servidor). Próximo exemplo: [POP3ClientExample](../POP3ClientExample), que baixa essa mensagem.
