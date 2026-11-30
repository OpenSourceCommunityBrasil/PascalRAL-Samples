# ChatSlackExample

Um bot no Slack com o `TRALChatSlack` em Socket Mode: o bot abre um WebSocket com o Slack, então não precisa de servidor público nem de HTTPS. Use quando o bot fica atrás de um firewall.

## O que você precisa

Um app seu em [api.slack.com/apps](https://api.slack.com/apps): escopos do bot `chat:write`, `app_mentions:read`, `channels:history` e `im:history`, instalado no workspace (token `xoxb-...` em `RAL_SLACK_TOKEN`); Socket Mode ligado e um token de app `xapp-...` com `connections:write` em `RAL_SLACK_APP_TOKEN`. Nenhum dos dois é escrito na tela. Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô recebe a mensagem em `OnMessage` e responde com `Bot.Reply`.
2. O canal (`TRALChatSlack`) lê o token do bot da variável de ambiente (`TokenSource`, `TokenName`).
3. `AppTokenName` diz a variável do token de app e `ReceiveMode := crmPolling` liga o Socket Mode.
4. Ligue canal e robô e `Active := True`.

O resto (o robô, as rotas) está em `ChatBotExample`. Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, `RALModuleChatSlackPackage`, um motor de cliente (`fphttpral` no Lazarus, `netHTTP` no Delphi), `RALNetPackage` e `PascalRAL`. Com OpenSSL ao lado do executável. Compile, defina as duas variáveis e execute.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
Set RAL_SLACK_TOKEN (the xoxb bot token) and RAL_SLACK_APP_TOKEN (the xapp app token): create the app at api.slack.com/apps (see the README). Nothing was connected.
```

Com elas, uma mensagem ao bot aparece como `received: ...` e é respondida com `You said "...".` (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot no Slack](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-slack). Exemplos parecidos: `ChatDiscordExample`, `ChatTeamsExample`.
