# ChatMessengerExample

Um robô no Facebook Messenger com o `TRALChatMeta`; o mesmo canal atende as mensagens do Instagram. A Meta chama o webhook do seu programa a cada mensagem e o robô responde pela Graph API (a API da Meta). Mostra também os botões de resposta rápida: o `/start` oferece dois e a escolha chega em `OnCallback`.

## O que você precisa

Um app seu em [developers.facebook.com](https://developers.facebook.com) com o produto Messenger e uma página do Facebook ligada a ele:

- `RAL_MESSENGER_TOKEN`: o token de acesso da página;
- `RAL_MESSENGER_PAGE_ID`: o id da página;
- `RAL_MESSENGER_APP_SECRET`: Configurações do app > Básico > Chave secreta do app, que assina cada webhook;
- `RAL_MESSENGER_VERIFY_TOKEN`: um texto qualquer que você inventa, que a Meta devolve ao cadastrar a URL;
- opcional: `RAL_CHAT_PORT` (padrão 8080).

Nenhuma aparece na tela. Sem as quatro o programa diz o que falta e sai com código 0; **ele nunca se conecta à Meta sem a sua conta**.

## Passo a passo

1. O robô (`TRALChatBot`): `OnMessage` devolve o texto, o comando `/start` responde com dois botões (`AddButton`) e `OnCallback` recebe o que foi escolhido em `CallbackData`.
2. O canal (`TRALChatMeta`): `TokenSource := tsEnvironment` e `TokenName` para o token, `AppSecret` (a assinatura de cada webhook é conferida), `VerifyToken` e `PageId`.
3. O módulo de webhook (`TRALChatWebhookModule`) cria a rota `/meta` no servidor (o servidor mínimo está no [ConsoleApplication](../ConsoleApplication), o módulo no [ChatBotExample](../ChatBotExample)).

## Como rodar

Pacotes: `PascalRAL`, o motor (`NetHttpRAL` e `IndyRAL` no Delphi), `RALModuleChatPackage` e `RALModuleChatMetaPackage`. Compile, defina as variáveis e execute. A Meta só chama endereços públicos com HTTPS: publique a porta com um túnel (ngrok, cloudflared) ou um proxy reverso e cadastre `<endereço público>/meta` no painel do app (Webhooks, objeto `page`, campos `messages` e `messaging_postbacks`) com o valor de `RAL_MESSENGER_VERIFY_TOKEN`. Enter encerra.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
Set RAL_MESSENGER_TOKEN, RAL_MESSENGER_APP_SECRET, RAL_MESSENGER_VERIFY_TOKEN and RAL_MESSENGER_PAGE_ID (see the README). Nothing was connected.
```

Com elas, o programa mostra `Webhook: http://localhost:8080/meta ...`, cada mensagem aparece como `received: ...` e é respondida (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot). Parecido: [ChatWhatsAppExample](../ChatWhatsAppExample).
