# MailExample

Enviar e-mail por SMTP com o `TRALSMTPClient`. SMTP é o protocolo com que um programa entrega uma mensagem a um servidor de e-mail, que a repassa ao destinatário. Este exemplo mostra as duas pontas num programa só: um `TRALSMTPServer` (o servidor que recebe) na porta 2525 e o cliente que envia para ele, então roda sem conta nem servidor de verdade. Use o cliente quando a sua aplicação precisa mandar e-mail (aviso, recibo, relatório).

## Passo a passo

1. Suba o `TRALSMTPServer` só na porta comum (`Port := 2525`, `SubmissionPort := 0`, `TLSPort := 0`, sem TLS). O evento `OnRcptTo` aceita apenas endereços de `example.com` (um servidor que aceita qualquer endereço vira um relé aberto) e `OnMessage` mostra cada mensagem que chega.
2. Aponte o `TRALSMTPClient` para ele: `Host`, `Port` e `Security := msNone`. Com um provedor de verdade, troque por `msStartTLS` (porta 587) ou `msImplicitTLS` (porta 465), preencha `UserName` e `Password` (no Gmail, uma senha de app) e deixe a OpenSSL, a biblioteca de criptografia, ao lado do executável.
3. Monte o `TRALMailMessage`: remetente, destinatários, assunto, texto, HTML e um anexo CSV.
4. `Send` envia e `Results` traz a resposta do servidor a cada destinatário: 250 para o aceito, 550 para o recusado.

O resto de um programa de console está em [ConsoleApplication](../ConsoleApplication).

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage` (que usa `RALNetPackage`, `RALCryptoCurvesPackage` e `RALHostingJobQueuePackage`). Compile e execute; o programa sai sozinho.

## O que aparece na tela

```
SMTP server running on port 2525
server: from <ana@example.com> to bob@example.com, "Report for Bob", 1 attachment(s)
client: bob@example.com -> 250 2.1.5 ok
client: someone@elsewhere.org -> 550 5.7.1 relay not permitted
```

## Depois

Guia: [Enviar e-mail](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-envio) e [Servidor SMTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-servidor). Assinar a mensagem com DKIM: [DKIMExample](../DKIMExample). Enviar em segundo plano, com nova tentativa: [MailQueueExample](../MailQueueExample). Mandar pelo HTTP: [MailRestExample](../MailRestExample).
