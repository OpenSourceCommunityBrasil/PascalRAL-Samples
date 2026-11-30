# SSEExample

Eventos do servidor (Server-Sent Events, SSE): a rota manda eventos enquanto roda, com `SendEvent`, e o cliente recebe cada um assim que chega, em `OnServerEvent`, com `id`, nome do evento e dados. Use para progresso de uma tarefa longa, notificações ao navegador (`EventSource`) ou um cliente MCP. `EventSource` é a API do navegador que recebe esses eventos; um cliente MCP (o protocolo que liga assistentes de IA a ferramentas) também os usa. Servidor e cliente rodam no mesmo programa porque o esquema só se vê com as duas pontas; o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Servidor:** a rota (marcada `Streaming := True`) chama `AResponse.SendEvent(dados, evento, id)` quatro vezes e uma quinta com o evento `done`. O primeiro `SendEvent` já envia status e cabeçalhos como `text/event-stream`. `SendEvent` devolve `False` se o cliente foi embora, e a rota para.
2. **Cliente, o tratador:** `Arrived` recebe um `TRALSSEEvent` completo (`Id`, `Event`, `Data`, `Retry`); `ACancel := True` fecharia a conexão.
3. **Cliente, a chamada:** `Client.Get('progress', Tratador, Resposta)` só volta quando o fluxo termina; os eventos chegaram ao tratador enquanto isso, na mesma thread (linha de execução) que fez a chamada, ou seja, o `Get` fica esperando e o tratador roda dentro dele.

O motor (a biblioteca HTTP que o RAL usa) precisa enviar ao vivo (Indy, fpHTTP, Sagui, que é a biblioteca C libsagui, ou Synopse `smThreads`, o modo do mORMot2 com uma thread por conexão); o exemplo usa Indy no Delphi e fpHTTP no Lazarus, numa porta livre (`Port := 0`, `BoundPort`).

## Como rodar

Pacotes: `PascalRAL` e `IndyRAL` (Delphi) ou `fphttpral` (Lazarus). Compile e execute.

## O que aparece na tela

```
id=1 event=progress data={"step":1}
id=2 event=progress data={"step":2}
id=3 event=progress data={"step":3}
id=4 event=progress data={"step":4}
id=5 event=done data=finished
status 200, text/event-stream; charset=utf-8
```

(Saída do Lazarus no Linux; os eventos aparecem um a um, com 200 ms entre eles.)

## Depois

Guia: [Resposta em fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/resposta-em-fluxo). Para bytes em vez de eventos, o [StreamDownloadExample](../StreamDownloadExample).
