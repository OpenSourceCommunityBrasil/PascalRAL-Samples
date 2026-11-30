# ChatTelegramExample

Um robô no Telegram com o `TRALChatTelegram`, recebendo por *polling*: o próprio robô pergunta ao Telegram, de tempos em tempos, se há mensagens novas, então não precisa de servidor público nem de HTTPS. Use quando o robô roda atrás de um firewall ou na sua máquina. Se preferir que o Telegram chame o seu servidor (webhook), veja o [ChatBotExample](../ChatBotExample) e o guia da wiki.

## O que você precisa

Um robô seu: no Telegram, converse com **@BotFather**, mande `/newbot` e guarde o token. Ele vai na variável `RAL_TELEGRAM_TOKEN` (nunca é escrito na tela). Sem a variável o programa diz o que falta e sai com código 0; **ele nunca se conecta ao Telegram sem o seu token**.

## Passo a passo

1. O robô (`TRALChatBot`): `OnMessage` trata texto e foto (devolve o texto, ou o tamanho da imagem), o comando `/start` é um item de `Commands` que responde com dois botões, e a escolha de um botão chega em `OnCallback` (o `Id` dado ao `AddButton` volta em `CallbackData`).
2. O canal (`TRALChatTelegram`) lê o token da variável (`TokenSource := tsEnvironment`, `TokenName`).
3. `ReceiveMode := crmPolling` liga o polling.
4. Ligue canal e robô (`Telegram.Bot`, `Bot.Channels.Add.Channel`), confira o token com `TestToken` (pergunta ao Telegram quem é o robô, sem enviar nada) e `Active := True`.

## Como rodar

Pacotes: `PascalRAL`, o motor de cliente (`NetHttpRAL` no Delphi, `fphttpral` no Lazarus), `RALModuleChatPackage` e `RALModuleChatTelegramPackage`, com a OpenSSL (a biblioteca de criptografia que o RAL carrega para HTTPS) ao lado do executável no Windows. Compile, defina a variável e execute; Enter encerra.

No bash: `RAL_TELEGRAM_TOKEN=... ./ralChatTelegramExample`. No Windows (`cmd`): `set RAL_TELEGRAM_TOKEN=...` e depois o `.exe`.

## O que aparece na tela

Sem a variável (o que foi provado aqui, sem conta):

```
Set RAL_TELEGRAM_TOKEN (the token @BotFather gives with /newbot). Nothing was connected.
```

Com o token, o programa imprime quem é o robô, e cada mensagem aparece como `received: ...` e é respondida (não provado aqui: exige uma conta).

## Depois

Guia: [Chatbot no Telegram](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-telegram). Outros canais: [ChatWhatsAppExample](../ChatWhatsAppExample), [ChatSlackExample](../ChatSlackExample), [ChatDiscordExample](../ChatDiscordExample). Conversa em etapas: [ChatFlow](../../VCL/ChatFlow).
