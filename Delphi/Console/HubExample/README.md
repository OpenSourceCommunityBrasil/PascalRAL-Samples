# HubExample

Um *hub* é um WebSocket com um protocolo por cima: o cliente **chama métodos** do servidor pelo nome e recebe **eventos** pelo nome, e o servidor manda um evento a todos, a um grupo ou a um usuário. O `TRALHubModule` (pacote `RALModuleWebSocketPackage`) traz o protocolo (mensagens JSON), o script de navegador `ralhub.js` (servido pelo próprio módulo) e o cliente `TRALHubClient` para Delphi e Lazarus. Use para chat, painéis e notificações em que mais de um cliente precisa receber o mesmo evento. Um WebSocket simples, sem esse protocolo, está no [WebSocketExample](../WebSocketExample).

Com mais de um servidor, o hub só alcança as conexões do seu servidor; o *backplane* leva os eventos aos demais: [HubRedisExample](../HubRedisExample) e [HubMQTTExample](../HubMQTTExample).

## Passo a passo

1. O hub: `Hub.Server`, `Hub.Path` (a rota WebSocket) e `ClientGroups := True`, que deixa o cliente entrar e sair de grupos. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
2. Os métodos que o cliente pode chamar: `Hub.Methods.AddMethod('Chat.Send', evento)`. O módulo serve `/ralhub.js` sozinho; a página do exemplo o carrega e usa `new RalHub('/chat')`, `on`, `start`, `join` e `invoke`.
3. O método: `ACall.ArgAsString(i)` lê os argumentos (aqui `[sala, texto]`), `Hub.EmitToGroup(sala, evento, argumentos)` manda o evento só a quem entrou no grupo e `ReturnJSON` responde a quem chamou. Há também `Emit` (todos), `EmitToUser` e `EmitExcept`. O envio só enfileira para cada conexão (limite `MaxQueued`); um cliente que não lê acaba fechado.
4. Os clientes Delphi/Lazarus: `TRALHubClient` com `URL`, `OnHubEvent`, `Connect`, `JoinGroup` e `Invoke` (espera a resposta, até `InvokeTimeout`). O programa liga dois: um entra em `lobby`, o outro em `other`; só o primeiro recebe a mensagem enviada a `lobby`.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebSocketPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute o projeto (`RALHubExample.dpr` no Delphi, `ralHubExample.lpi` no Lazarus). O programa sobe na porta 8090, faz o que o passo 4 descreve e sai. Com `--serve` ele continua no ar até o ENTER: abra http://localhost:8090/ em duas abas do navegador e o que for digitado numa aparece nas duas (a página carrega `/ralhub.js` do próprio servidor).

## O que aparece na tela

```
Hub at ws://localhost:8090/chat, page at http://localhost:8090/
lobby client got Chat.Message ["hello"]
Chat.Send returned true
```

O `other client` não aparece: ele não está no grupo `lobby`.

## Depois

Guia: [Hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs). Vários servidores: [HubRedisExample](../HubRedisExample) e [HubMQTTExample](../HubMQTTExample). O mesmo para os clientes oficiais da Microsoft: [SignalRExample](../SignalRExample).
