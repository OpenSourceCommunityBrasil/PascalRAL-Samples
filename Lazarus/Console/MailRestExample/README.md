# MailRestExample

Mandar e-mail por HTTP: o `TRALMailRestModule` põe no servidor a rota `POST /mail/send`, que recebe um JSON ou um formulário e envia a mensagem por um `TRALSMTPClient`. Use quando o e-mail precisa sair de um site, de um aplicativo ou de outro serviço que só fala HTTP. A rota `POST /contact` mostra a outra forma de enviar de dentro do seu código, a ação `TRALSendMail`.

## Passo a passo

1. Prepare o `TRALSMTPClient` que enviará. Aqui ele aponta (`Security := msNone`) para um `TRALSMTPServer` na porta 2525 que só mostra o que chega (o outro lado do e-mail está no [MailExample](../MailExample)); com um provedor de verdade, troque `Host`, `Port`, `Security`, `UserName` e `Password`.
2. Ligue o `TRALMailRestModule` ao servidor HTTP: `Domain := '/mail'` dá a rota `/mail/send`, `Client` é o cliente do passo 1 (cada pedido usa uma cópia dele), `DefaultFrom` é o autor padrão e `AllowedFrom` limita o `from` aceito (lista vazia: só o `DefaultFrom`). `OnBeforeSend` pode alterar ou recusar a mensagem que o pedido montou; aqui põe `[site]` no assunto e recusa quem tem "spam" nele (422).
3. A ação `TRALSendMail`, criada em código: `Message` é o modelo de todo envio, `OnPrepare` pode ajustar a cópia de cada envio e `Send` envia. A rota `/contact` troca o texto do modelo (uma trava, porque cada pedido roda numa thread) e chama `Send`.
4. Ative o servidor HTTP (o básico de um servidor está em [ConsoleApplication](../ConsoleApplication)): porta 8000, com o fpHTTP.

## Como rodar

Pacotes: `PascalRAL`, `fphttpral`, `RALNetPackage`, `RALHostingJobQueuePackage` e `RALModuleMailPackage`. Compile e execute; ele fica no ar até o Enter. A unidade `RALMailActions` usa o `ActnList` da LCL, por isso o projeto tem o `Interfaces` e o pacote LCL. 

Em outro terminal (no Windows, o `curl.exe` do sistema; aspas duplas e `\"` no JSON):

```
curl -X POST http://127.0.0.1:8000/mail/send -H "Content-Type: application/json" -d '{"to":"bob@example.com","subject":"Hello","text":"Hi Bob"}'
curl -X POST http://127.0.0.1:8000/mail/send -F to=bob@example.com -F subject=Report -F text=attached -F file=@report.csv
curl -X POST http://127.0.0.1:8000/contact -d "message=Please call me"
curl -X POST http://127.0.0.1:8000/mail/send -H "Content-Type: application/json" -d '{"to":"bob@example.com","subject":"spam","text":"x"}'
```

## O que aparece na tela

No programa:

```
HTTP server on port 8000, SMTP sink on port 2525
Try: curl -X POST http://127.0.0.1:8000/mail/send ...
Enter to stop...
smtp: from <site@example.com> to bob@example.com, 403 bytes
smtp: from <site@example.com> to support@example.com, 425 bytes
```

No `curl`, o primeiro, o terceiro e o quarto pedidos:

```
{"messageId":"0ac2e8f56b71abfaaca61d7a8ea5ba95@example.com","recipients":[{"address":"bob@example.com","accepted":true,"code":250,"reply":"2.1.5 ok"}]}
{"sent":true}
{"error":"subject refused"}
```

## Depois

Guia: [E-mail por HTTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-rest). Exemplo anterior: [MailExample](../MailExample).
