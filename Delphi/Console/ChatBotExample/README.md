# ChatBotExample

Um robô de chat que **recebe por webhook** com o PascalRAL 2.0. Um *webhook* é um endereço do seu programa que a plataforma (a Meta, no WhatsApp e no Messenger) chama a cada mensagem nova, em vez de o robô ficar perguntando. O `TRALChatWebhookModule` recebe a chamada, confere a assinatura (o `X-Hub-Signature-256`, calculado com a chave secreta do app, a *App Secret*) e entrega a mensagem ao `TRALChatBot`, que a trata no `OnMessage` ou num comando. Use quando o robô roda num servidor que a plataforma alcança por HTTPS.

## Passo a passo

1. O robô (`TRALChatBot`): `OnMessage` trata o texto (aqui devolve o que a pessoa disse e quantas mensagens a conversa já mandou, um valor guardado em `Bot.Sessions`, a memória de cada conversa) e um comando (`/time`, que responde a hora do computador) é um item de `Bot.Commands`.
2. O canal: o `TRALChatWhatsApp` ou o `TRALChatMeta` (Messenger), conforme as variáveis definidas. `TokenSource := tsEnvironment` lê o token de acesso da variável; `AppSecret` confere a assinatura de cada webhook (um pedido sem assinatura válida é recusado) e `VerifyToken` é o texto que a plataforma manda para provar que o endereço é seu.
3. O módulo de webhook (`TRALChatWebhookModule`) liga o robô ao servidor e cria a rota do canal (`/whatsapp` ou `/meta`). O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).

## Variáveis de ambiente

| Canal | Variáveis |
| --- | --- |
| WhatsApp | `RAL_WHATSAPP_TOKEN`, `RAL_WHATSAPP_APP_SECRET`, `RAL_WHATSAPP_VERIFY_TOKEN`, `RAL_WHATSAPP_PHONE_ID` |
| Messenger | `RAL_MESSENGER_TOKEN`, `RAL_MESSENGER_APP_SECRET`, `RAL_MESSENGER_VERIFY_TOKEN`, `RAL_MESSENGER_PAGE_ID` |
| Servidor | `RAL_CHAT_PORT` (padrão 8080) |

Sem nenhum canal completo o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**. De onde tirar cada valor: [ChatWhatsAppExample](../ChatWhatsAppExample) e [ChatMessengerExample](../ChatMessengerExample).

## Como rodar

Pacotes: `PascalRAL`, o motor (`NetHttpRAL` e `IndyRAL` no Delphi), `RALModuleChatPackage` e `RALModuleChatMetaPackage`. Compile, defina as variáveis de um canal e execute. A Meta só chama endereços públicos com HTTPS: publique a porta com um túnel (ngrok, cloudflared) ou um proxy reverso e cadastre `<endereço público>/whatsapp` (ou `/meta`) no painel do app, com o valor de `..._VERIFY_TOKEN`. Enter no console encerra.

No bash: `RAL_CHAT_PORT=8080 RAL_WHATSAPP_TOKEN=... ./ralChatBotExample`. No Windows (`cmd`), uma linha `set NOME=valor` por variável antes de rodar o `.exe`.

## O que aparece na tela

Sem variáveis:

```
Set the RAL_WHATSAPP_* variables (TOKEN, APP_SECRET, VERIFY_TOKEN, PHONE_ID) or the RAL_MESSENGER_* ones (TOKEN, APP_SECRET, VERIFY_TOKEN, PAGE_ID). Nothing was connected.
```

Com as do WhatsApp (valores de mentira, só para provar o webhook sem falar com a Meta):

```
Webhook: http://localhost:18080/whatsapp
Publish it with HTTPS and give the address to the platform. Press Enter to stop.
```

E a verificação que a Meta faz ao cadastrar a URL, com o `curl`: o desafio certo volta (`curl "http://127.0.0.1:18080/whatsapp?hub.mode=subscribe&hub.verify_token=vt&hub.challenge=12345"` responde `12345`), com o token errado a resposta é 403, e um POST sem assinatura é 401. Com uma conta de verdade, cada mensagem aparece como `whatsapp/<número>: <texto>` e é respondida (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot). Um exemplo por canal: [ChatWhatsAppExample](../ChatWhatsAppExample), [ChatMessengerExample](../ChatMessengerExample), [ChatTelegramExample](../ChatTelegramExample); o Telegram já saiu daqui, e o envio de modelo do WhatsApp também. Conversa em etapas: [ChatFlow](../../VCL/ChatFlow).
