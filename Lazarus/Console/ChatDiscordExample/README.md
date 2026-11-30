# ChatDiscordExample

Um bot no Discord com o `TRALChatDiscord`: o bot abre uma conexão (o *gateway*, um WebSocket, isto é, uma conexão que fica aberta nos dois sentidos) com o Discord e responde às mensagens dos canais. Use quando o bot deve conversar no Discord sem ter um servidor público.

## O que você precisa

Um bot seu: no [portal de desenvolvedores](https://discord.com/developers/applications) crie uma aplicação e um bot, ligue o *Message Content Intent* (a permissão, no portal, para o bot ler o texto das mensagens; sem ela ele recebe mensagens vazias), convide o bot ao servidor (escopos `bot` e `applications.commands`) e ponha o token do bot em `RAL_DISCORD_TOKEN`. `RAL_DISCORD_APP_ID` (o Application ID) é opcional aqui. O token nunca é escrito na tela. Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô (`TRALChatBot`) recebe a mensagem em `OnMessage` e responde com `Bot.Reply`.
2. O canal (`TRALChatDiscord`) lê o token da variável de ambiente (`TokenSource := tsEnvironment`, `TokenName`).
3. `ReceiveMode := crmPolling` liga o gateway do Discord: o bot abre a conexão, então não precisa de servidor. (Comandos de barra e botões chegam por webhook HTTPS, outro assunto da wiki.)
4. Ligue canal e robô (`Discord.Bot` e `Bot.Channels.Add.Channel`) e `Active := True`.

O resto (o robô, as rotas) está em [ChatBotExample](../ChatBotExample). Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, `RALModuleChatDiscordPackage`, um motor de cliente (`fphttpral` no Lazarus, `netHTTP` no Delphi), `RALNetPackage` e `PascalRAL`. Com OpenSSL (a biblioteca de criptografia que o RAL carrega para HTTPS e WebSocket seguro) ao lado do executável. No Lazarus, `fphttpral` é o pacote do motor de cliente HTTP do Free Pascal (`fpHTTP`). Compile, defina `RAL_DISCORD_TOKEN` e execute.

## O que aparece na tela

Sem a variável (o que foi provado aqui, sem conta):

```
RAL_DISCORD_TOKEN is not set: create a bot in the Discord developer portal and put its token there (see the README). Nothing was connected.
```

Com o token, ao escrever num canal que o bot vê: `received: olá` na tela e a resposta `You said "olá".` no canal (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot no Discord](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-discord). Exemplos parecidos: [ChatSlackExample](../ChatSlackExample), [ChatTeamsExample](../ChatTeamsExample).
