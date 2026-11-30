# SignalRExample

*SignalR* é a biblioteca da Microsoft (ASP.NET Core) para chamadas e eventos em tempo real: o cliente chama métodos do servidor pelo nome e o servidor chama métodos do cliente. O `TRALSignalRModule` (pacote `RALModuleSignalRPackage`) fala o protocolo dela, então os clientes oficiais (`@microsoft/signalr` no navegador e no Node, `Microsoft.AspNetCore.SignalR.Client` no .NET) conectam num servidor RAL sem nenhum adaptador. Use quando já existe um cliente SignalR (um front-end, um app .NET); para clientes Delphi/Lazarus, o [HubExample](../HubExample) é o caminho mais direto. Só JSON sobre WebSocket.

## Passo a passo

1. O hub: `Hub.Path := '/chat'` e `Hub.Server`. Os clientes pedem `/chat/negotiate` (o módulo responde) e abrem o WebSocket em `/chat`. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
2. Os métodos que o cliente chama por nome, com `Hub.Methods.AddMethod`: `SendMessage(usuário, texto)` manda o evento `ReceiveMessage` a todos (`Hub.Send`; ele só enfileira em cada conexão, limitado por `MaxQueued`, e nunca espera); `Echo(texto)` devolve o texto (`ReturnText`); `Counter(n)` é um *stream*: manda `n` números, um a cada 200 ms (`SendItem`), e o cliente recebe pelo `stream(...).subscribe`.
3. `OnConnect` e `OnDisconnect` avisam quando uma conexão entra e sai.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebSocketPackage`, `RALModuleSignalRPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute o projeto (`RALSignalRExample.dpr` no Delphi, `ralsignalrexample.lpi` no Lazarus): o programa sobe na porta 8095 e espera ENTER.

Abra http://localhost:8095/ para uma página de chat que carrega o cliente oficial de uma CDN (precisa de internet), ou use o cliente do Node (`npm install @microsoft/signalr`):

```js
const signalR = require("@microsoft/signalr");
const c = new signalR.HubConnectionBuilder().withUrl("http://localhost:8095/chat").build();
c.on("ReceiveMessage", (u, m) => console.log("ReceiveMessage " + u + ": " + m));
(async () => {
  await c.start();
  console.log(await c.invoke("Echo", "hi"));
  await c.invoke("SendMessage", "node", "hello");
  await new Promise(res => c.stream("Counter", 3).subscribe({ next: x => console.log("counter " + x), complete: res }));
  await c.stop();
})();
```

## O que aparece na tela

No console do servidor, enquanto o cliente do Node roda:

```
SignalR hub at http://localhost:8095/chat; page at http://localhost:8095/
Press ENTER to finish
connected 1
disconnected 1
```

No Node:

```
echo: hi
ReceiveMessage node: hello
counter 1
counter 2
counter 3
```

## Depois

Guia: [SignalR](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/signalr). O hub próprio do RAL, para clientes Delphi/Lazarus e navegador: [HubExample](../HubExample); o WebSocket por baixo: [WebSocketExample](../WebSocketExample).
