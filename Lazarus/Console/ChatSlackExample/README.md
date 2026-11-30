# ChatSlackExample

Um bot no Slack com o `TRALChatSlack` em Socket Mode (o modo em que o próprio bot abre um WebSocket, uma conexão que fica aberta nos dois sentidos, com o Slack, em vez de o Slack chamar um endereço seu): assim não precisa de servidor público nem de HTTPS. Use quando o bot fica atrás de um firewall.

## O que você precisa

Um app seu em [api.slack.com/apps](https://api.slack.com/apps), instalado num *workspace* (o espaço de trabalho do Slack, a "conta" da sua equipe). Os *escopos* são as permissões que o app pede: `chat:write` (enviar mensagens), `app_mentions:read` (ler quando alguém o menciona), `channels:history` e `im:history` (ler mensagens de canais e de conversas diretas). Há dois tipos de token: o do bot, `xoxb-...`, com que ele age no workspace (`RAL_SLACK_TOKEN`), e o do app, `xapp-...`, com o escopo `connections:write`, que só serve para abrir a conexão do Socket Mode (`RAL_SLACK_APP_TOKEN`; ligue o Socket Mode no app). Nenhum dos dois é escrito na tela. Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô recebe a mensagem em `OnMessage` e responde com `Bot.Reply`.
2. O canal (`TRALChatSlack`) lê o token do bot da variável de ambiente (`TokenSource`, `TokenName`).
3. `AppTokenName` diz a variável do token de app e `ReceiveMode := crmPolling` liga o Socket Mode.
4. Ligue canal e robô e `Active := True`.

O resto (o robô, as rotas) está em [ChatBotExample](../ChatBotExample). Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, `RALModuleChatSlackPackage`, um motor de cliente (`fphttpral` no Lazarus, `netHTTP` no Delphi), `RALNetPackage` e `PascalRAL`. Com OpenSSL (a biblioteca de criptografia que o RAL carrega para HTTPS e WebSocket seguro) ao lado do executável. Compile, defina as duas variáveis e execute.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
Set RAL_SLACK_TOKEN (the xoxb bot token) and RAL_SLACK_APP_TOKEN (the xapp app token): create the app at api.slack.com/apps (see the README). Nothing was connected.
```

Com elas, uma mensagem ao bot aparece como `received: ...` e é respondida com `You said "...".` (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot no Slack](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-slack). Exemplos parecidos: [ChatDiscordExample](../ChatDiscordExample), [ChatTeamsExample](../ChatTeamsExample).
