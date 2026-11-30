# ChatFlow

Uma conversa em etapas num robô do Telegram, montada **no Object Inspector** com o `TRALChatFlow`: o robô pergunta o nome, o sabor e a quantidade de um pedido de pizza, valida cada resposta (texto, uma opção, um número) e, ao fim, entrega tudo junto. Use quando o robô precisa de um formulário dentro do chat. O código quase não existe: quem conduz a conversa é o componente.

## Passo a passo

1. `Bot1` (`TRALChatBot`): `Channels` liga o canal e `PersistFile` (`chatflow.sessions`) guarda a etapa de cada conversa, que sobrevive a um reinício.
2. `Telegram1` (`TRALChatTelegram`): `TokenSource = tsEnvironment` e `TokenName = RAL_TELEGRAM_TOKEN` leem o token da variável; `ReceiveMode = crmPolling` faz o robô perguntar ao Telegram por mensagens novas (sem servidor público); `Bot` o liga ao robô.
3. `Flow1` (`TRALChatFlow`): `StartCommand = pedido` (a pessoa manda `/pedido`), `Steps` (cada etapa tem `Name`, `Prompt` e `Validation`: `fvText`, `fvOptions` com `Options`, `fvInteger`), `FinishText` (as chaves `{nome}`, `{sabor}`, `{quantidade}` viram as respostas), `CancelWords` (as palavras que abandonam a conversa), `OnFinish` e `OnCancel`.
4. O código: `Iniciar` confere a variável e o token (`TestToken`, que pergunta ao Telegram quem é o robô, sem enviar nada) e liga o canal (`Active := True`).
5. `OnFinish` lê as respostas na sessão da conversa (`AContext.GetValue('nome')`) e as mostra no memo.

## Como rodar

Pacotes: `PascalRAL`, `fphttpral` (o motor de cliente), `RALModuleChatPackage` e `RALModuleChatTelegramPackage`, com a OpenSSL (a biblioteca de criptografia que o RAL carrega para HTTPS) ao lado do executável no Windows. Crie um robô no Telegram com o **@BotFather** (`/newbot`) e ponha o token na variável `RAL_TELEGRAM_TOKEN` **antes de abrir o programa**. Abra `chatflowexample.lpi` no Lazarus, compile, execute, clique em **Iniciar** e mande `/pedido` ao robô. Sem a variável o formulário diz o que falta e não se conecta a nada. O formulário `principal.lfm` liga os componentes; o `.pas` só trata os eventos.

## O que aparece na tela

Sem a variável (clicando em **Iniciar**), o memo mostra:

```
Defina a variavel de ambiente RAL_TELEGRAM_TOKEN com o token do @BotFather.
```

Com ela, mostra quem é o robô e, ao fim de uma conversa, `Pedido de Ana: 2 pizza(s) de calabresa` (não provado aqui: exige uma conta; o formulário só foi compilado).

## Depois

Guia: [Conversa em etapas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-fluxo). O robô e seus comandos: [ChatBotExample](../../Console/ChatBotExample); o canal: [ChatTelegramExample](../../Console/ChatTelegramExample).
