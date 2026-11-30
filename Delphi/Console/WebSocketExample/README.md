# WebSocketExample

Uma conexão HTTP comum acaba quando o servidor responde. Uma rota **WebSocket** continua aberta depois do aperto de mão (o *handshake*, que começa como um GET com `Upgrade: websocket`), e servidor e cliente trocam mensagens de texto ou binárias quando quiserem: chat, painéis ao vivo, notificações. O `TRALWebSocketModule` (pacote `RALModuleWebSocketPackage`) cria as rotas, e o `TRALWebSocketClient` conecta a elas de um programa Delphi ou Lazarus. Se só o servidor fala, a [resposta em fluxo](../SSEExample) é mais simples.

Este exemplo é só o eco e o cliente. Chamadas com resposta, eventos e grupos de conexões, em cima do WebSocket, estão no [HubExample](../HubExample).

## Passo a passo

1. O módulo e a rota: `Domain := '/ws'` e `CreateWebSocketRoute('/echo', evento)` dão `ws://servidor:porta/ws/echo`. `Deflate := True` liga o permessage-deflate (compressão de cada mensagem, usada se o cliente oferecer). O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
2. O evento da rota roda numa thread do servidor a cada mensagem; `AConnection.Send` só **enfileira** a resposta: a fila de cada conexão é limitada por `MaxQueued` (4 MB) e uma thread de escrita a esvazia. Passado o limite, `Send` espera até `SendTimeout` (10 s) e, se o cliente continua sem ler, a conexão fecha com o código 1008.
3. O cliente: `URL`, `OnMessage`, `Connect`, `Send` e `Disconnect`. O `OnMessage` roda na thread de leitura do cliente (`SyncEvents := True` o traz para a thread principal).

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebSocketPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus; Sagui, http.sys, UniGUI e CGI não têm WebSocket). Compile e execute o projeto (`RALWebSocketExample.dpr` no Delphi, `ralWebSocketExample.lpi` no Lazarus). O programa sobe na porta 8090, conecta o cliente, manda `ping` e sai. Com `--serve` ele continua no ar até o ENTER, para você conectar de fora em `ws://localhost:8090/ws/echo`.

## O que aparece na tela

```
WebSocket echo at ws://localhost:8090/ws/echo
client received: echo: ping
```

## Depois

Guia: [WebSocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/websocket). Chamadas, eventos e grupos: [HubExample](../HubExample). Um WebSocket atrás de um proxy: [WebSocketProxyExample](../WebSocketProxyExample).
