# HubRedisExample

O hub WebSocket (`TRALHubModule`) entrega os eventos às conexões do **próprio** servidor. Com duas instâncias atrás de um balanceador, quem está ligado à B não receberia o que a A emitiu. O *backplane* `TRALHubRedisBackplane` (pacote `RALModuleWebSocketRedisPackage`) publica cada evento num canal do Redis (ou Valkey) e cada instância entrega às suas conexões o que as outras publicaram. Use quando já tem um Redis; sem ele, veja o [HubMQTTExample](../HubMQTTExample). Um *hub* é o ponto que reparte mensagens a todos os clientes WebSocket ligados.

## Passo a passo

1. O hub: `Hub.Server` e `Hub.Path` (o servidor mínimo está no [ConsoleApplication](../ConsoleApplication)).
2. O backplane: um `TRALRedisClient` (`Host`, `Port`, `Password`), `Backplane.Client`, `Backplane.Hub` e `Backplane.Channel`; o canal Redis é `ChannelPrefix` + `Channel` (padrão `ralhub:demo`). A assinatura começa quando o servidor liga e `Subscribed` diz quando está confirmada.
3. A sonda: um `TRALHubClient` ligado ao hub **desta** instância, que só imprime o que o hub entrega.
4. `Hub.Emit('Chat.Message', ...)`: o evento vai para as conexões locais e, pelo Redis, para as das outras instâncias.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleWebSocketPackage`, `RALStoreRedisPackage`, `RALModuleWebSocketRedisPackage` e o motor (`IndyRAL` / `fpHTTPRAL`).

Defina o Redis (sem `RAL_REDIS_HOST` o programa diz o que falta e sai com código 0):

```
export RAL_REDIS_HOST=127.0.0.1 RAL_REDIS_PORT=6379 RAL_REDIS_PASSWORD=...
```

No Windows (`cmd`), uma linha por variável: `set RAL_REDIS_HOST=127.0.0.1`, `set RAL_REDIS_PORT=6379`, `set RAL_REDIS_PASSWORD=...`.

Depois rode o programa **duas vezes**, a segunda **até 2 s depois** da primeira (em dois terminais):

```
HubRedisExample --port=8001
HubRedisExample --port=8002
```

Cada instância espera 3 s, emite um evento e sai 2 s depois. O Redis não guarda o evento para quem ainda não assinou: se a segunda instância subir mais de 2 s depois da primeira, uma das duas já terá emitido (ou saído) sem que a outra a ouvisse, e a linha "hello from ..." da outra não aparece.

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

O evento da 8001 chegou à sonda da 8002 pelo Redis. Se o Redis não confirma a assinatura, o programa imprime `The Redis did not answer (RAL_REDIS_HOST/PORT/PASSWORD).` e sai. É a mesma mensagem para qualquer falha (senha errada, porta errada, servidor desligado): o programa não mostra o motivo, então confira as três variáveis.

## Depois

Guia: [Hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs), seção "Vários servidores: o backplane", e [Redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis). O cliente Redis simples: [RedisExample](../RedisExample); com Redis em alta disponibilidade (Sentinel), o `Client` do backplane aponta para um `TRALRedisClient` ligado a um `TRALRedisSentinel` ([RedisSentinelExample](../RedisSentinelExample)); o mesmo pelo MQTT: [HubMQTTExample](../HubMQTTExample).
