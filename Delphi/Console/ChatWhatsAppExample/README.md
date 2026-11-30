# ChatWhatsAppExample

Um robô no WhatsApp pela API oficial, a *Cloud API* da Meta, com o `TRALChatWhatsApp`. A Meta chama o webhook do seu programa a cada mensagem e o robô responde pela API. O recurso que só o WhatsApp tem: fora da janela de 24 horas depois da última mensagem do cliente, uma empresa só pode escrever primeiro com um **modelo** (*template*), um texto que a Meta já aprovou; o comando `/template` mostra o envio de um.

## O que você precisa

Um app seu em [developers.facebook.com](https://developers.facebook.com) com o produto WhatsApp:

- `RAL_WHATSAPP_TOKEN`: o token de acesso (o temporário serve para testar; em produção, o de um usuário do sistema);
- `RAL_WHATSAPP_PHONE_ID`: o *Phone number ID* do número que envia (não o número);
- `RAL_WHATSAPP_APP_SECRET`: Configurações do app > Básico > Chave secreta do app, que assina cada webhook;
- `RAL_WHATSAPP_VERIFY_TOKEN`: um texto qualquer que você inventa, que a Meta devolve ao cadastrar a URL;
- opcionais: `RAL_WHATSAPP_TEMPLATE` (padrão `hello_world`), `RAL_WHATSAPP_TEMPLATE_LANG` (padrão `en_US`) e `RAL_CHAT_PORT` (padrão 8080).

Nenhuma aparece na tela. Sem as quatro primeiras o programa diz o que falta e sai com código 0; **ele nunca se conecta à Meta sem a sua conta**.

## Passo a passo

1. O robô (`TRALChatBot`): `OnMessage` devolve o texto e o comando `/template` é um item de `Commands`.
2. O canal (`TRALChatWhatsApp`): `TokenSource := tsEnvironment` e `TokenName` para o token, `AppSecret` (a assinatura de cada webhook é conferida), `VerifyToken` e `PhoneNumberId`.
3. O módulo de webhook (`TRALChatWebhookModule`) cria a rota `/whatsapp` no servidor (o servidor mínimo está no [ConsoleApplication](../ConsoleApplication), o módulo no [ChatBotExample](../ChatBotExample)).
4. O modelo: `TRALChatWhatsApp.TemplateMessage(ChatId, nome, idioma, [variáveis])` monta a mensagem e `Bot.Send(canal, mensagem)` a envia; as variáveis do modelo vão no array, na ordem (`['Ana', '#123']`).

## Como rodar

Pacotes: `PascalRAL`, o motor (`NetHttpRAL` e `IndyRAL` no Delphi), `RALModuleChatPackage` e `RALModuleChatMetaPackage`. Compile, defina as variáveis e execute. A Meta só chama endereços públicos com HTTPS: publique a porta com um túnel (ngrok, cloudflared) ou um proxy reverso, cadastre `<endereço público>/whatsapp` no painel do app (Webhooks, objeto `whatsapp_business_account`, campo `messages`) com o valor de `RAL_WHATSAPP_VERIFY_TOKEN` e envie uma mensagem de um número que esteja na lista de destinatários de teste do app. Enter encerra.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
Set RAL_WHATSAPP_TOKEN, RAL_WHATSAPP_APP_SECRET, RAL_WHATSAPP_VERIFY_TOKEN and RAL_WHATSAPP_PHONE_ID (see the README). Nothing was connected.
```

Com elas, o programa mostra `Webhook: http://localhost:8080/whatsapp ...`, cada mensagem aparece como `received: ...` e é respondida; `/template` faz chegar o modelo (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot no WhatsApp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-whatsapp). Parecido: [ChatMessengerExample](../ChatMessengerExample); sem a API oficial: [ChatWhatsAppWebExample](../ChatWhatsAppWebExample).
