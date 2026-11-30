# HubMQTTExample

O hub WebSocket (`TRALHubModule`) entrega os eventos às conexões do **próprio** servidor. Atrás de um balanceador, com duas instâncias, um usuário ligado à instância B não receberia o que a A emitiu. O *backplane* resolve: `TRALHubMQTTBackplane` (pacote `RALModuleWebSocketMQTTPackage`) publica cada evento num tópico MQTT e cada instância entrega às suas conexões o que as outras publicaram. Use quando já tem um broker MQTT; sem ele, veja o [HubRedisExample](../HubRedisExample). Um *hub* é o ponto que reparte mensagens a todos os clientes WebSocket ligados.

## Passo a passo

1. O hub: `Hub.Server` e `Hub.Path` (o servidor mínimo está no [ConsoleApplication](../ConsoleApplication)).
2. O backplane: um `TRALMQTTClient` com o endereço do broker, `Backplane.Client`, `Backplane.Hub` e `Backplane.Channel` (as instâncias do mesmo grupo usam o mesmo; o tópico é `ralhub/<Channel>`). O cliente conecta quando o servidor liga.
3. A sonda: um `TRALHubClient` ligado ao hub **desta** instância, que só imprime o que o hub entrega.
4. `Hub.Emit('Chat.Message', ...)`: o evento vai para as conexões locais e, pelo broker, para as das outras instâncias.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleWebSocketPackage`, `RALModuleMQTTPackage`, `RALModuleWebSocketMQTTPackage` e o motor (`IndyRAL` / `fpHTTPRAL`).

**Rode o [MQTTBrokerExample](../MQTTBrokerExample) antes** (`RAL_MQTT_HOST` e `RAL_MQTT_PORT`, padrão `127.0.0.1:1883`; sem broker o programa avisa e sai). Depois rode este programa **duas vezes**, a segunda **até 2 s depois** da primeira (em dois terminais):

```
HubMQTTExample --port=8001
HubMQTTExample --port=8002
```

Cada instância espera 3 s, emite um evento e sai 2 s depois. O broker não entrega o evento a quem ainda não assinou: com mais de 2 s entre as duas partidas, uma delas emite sem que a outra esteja ouvindo e o evento se perde.

## O que aparece na tela

Instância 8002 (a 8001 mostra as mesmas duas linhas de evento, na outra ordem possível):

```
[8002] hub on ws://127.0.0.1:8002/hub, emitting in 3 s
[8002] client got Chat.Message ["hello from 8001"]
[8002] client got Chat.Message ["hello from 8002"]
```

O evento da 8001 chegou à sonda da 8002 pelo broker. `EmitExcept` (emitir para todos menos um cliente) e as respostas de `Invoke` (a chamada de um método do servidor por um cliente, que devolve resposta só a quem chamou) ficam só no servidor local: não passam pelo broker.

## Depois

Guia: [Hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs), seção "Vários servidores: o backplane". O mesmo pelo Redis: [HubRedisExample](../HubRedisExample); o broker: [MQTTBrokerExample](../MQTTBrokerExample).
