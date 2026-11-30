# HubRedisExample

O hub WebSocket (`TRALHubModule`) entrega os eventos às conexões do **próprio** servidor. Com duas instâncias atrás de um balanceador, quem está ligado à B não receberia o que a A emitiu. O *backplane* `TRALHubRedisBackplane` (pacote `RALModuleWebSocketRedisPackage`) publica cada evento num canal do Redis (ou Valkey) e cada instância entrega às suas conexões o que as outras publicaram. Use quando já tem um Redis; sem ele, veja o `HubMQTTExample`.

## Passo a passo

1. O hub: `Hub.Server` e `Hub.Path` (o servidor mínimo está no `ConsoleApplication`).
2. O backplane: um `TRALRedisClient` (`Host`, `Port`, `Password`), `Backplane.Client`, `Backplane.Hub` e `Backplane.Channel`; o canal Redis é `ChannelPrefix` + `Channel` (padrão `ralhub:demo`). A assinatura começa quando o servidor liga e `Subscribed` diz quando está confirmada.
3. A sonda: um `TRALHubClient` ligado ao hub **desta** instância, que só imprime o que o hub entrega.
4. `Hub.Emit('Chat.Message', ...)`: o evento vai para as conexões locais e, pelo Redis, para as das outras instâncias.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleWebSocketPackage`, `RALStoreRedisPackage`, `RALModuleWebSocketRedisPackage` e o motor (`IndyRAL` / `fpHTTPRAL`).

Defina o Redis (sem `RAL_REDIS_HOST` o programa diz o que falta e sai com código 0):

```
export RAL_REDIS_HOST=127.0.0.1 RAL_REDIS_PORT=6379 RAL_REDIS_PASSWORD=...
```

Depois rode o programa **duas vezes**, com poucos segundos de diferença:

```
HubRedisExample --port=8001
HubRedisExample --port=8002
```

Cada instância espera 3 s e emite um evento.

## O que aparece na tela

Sem `RAL_REDIS_HOST`:

```
Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or Valkey server.
```

Instância 8002 (a 8001 mostra as mesmas duas linhas de evento, na outra ordem possível):

```
[8002] hub on ws://127.0.0.1:8002/hub, emitting in 3 s
[8002] client got Chat.Message ["hello from 8002"]
[8002] client got Chat.Message ["hello from 8001"]
```

O evento da 8001 chegou à sonda da 8002 pelo Redis. Com senha errada: `The Redis did not answer (RAL_REDIS_HOST/PORT/PASSWORD).`

## Depois

Guia: [Hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs), seção "Vários servidores: o backplane", e [Redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis). O cliente Redis simples: `RedisExample`; o mesmo pelo MQTT: `HubMQTTExample`.
