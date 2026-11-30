# RedisPubSubExample

*Pub/sub* (publicar e assinar) do Redis e do Valkey: quem publica numa *channel* (canal, um nome) alcança todos os que estão assinados nele naquele instante. O Redis não guarda nada para quem não está ouvindo. O `TRALRedisSubscriber` ouve numa conexão e numa *thread* (linha de execução) só dele, porque uma conexão assinada não aceita outros comandos. Use para avisar vários programas de um evento.

## Passo a passo

1. O cliente (`TRALRedisClient`: `Host`, `Port`, `Password`).
2. O assinante: `Subscriber.Client`, os canais em `Channels.Add` (também há `Patterns`, com curingas) e `OnMessage`, que roda na *thread* do assinante: deve ser curto e seguro para várias threads (aqui só guarda o texto e o programa principal imprime). `Active := True` começa a ouvir.
3. `WaitSubscribed` espera o Redis confirmar a assinatura; o que for publicado antes disso se perde.
4. `Redis.Publish(canal, texto)`, de qualquer conexão, entrega aos assinantes.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALStoreRedisPackage`. Defina o servidor (sem `RAL_REDIS_HOST` o programa diz o que falta e sai com código 0; **ele nunca se conecta a um servidor que você não indicou**):

```
export RAL_REDIS_HOST=127.0.0.1 RAL_REDIS_PORT=6379 RAL_REDIS_PASSWORD=...
```

No Windows (`cmd`), uma linha por variável: `set RAL_REDIS_HOST=127.0.0.1`, `set RAL_REDIS_PORT=6379`, `set RAL_REDIS_PASSWORD=...`. `RAL_REDIS_PORT` (padrão 6379) e `RAL_REDIS_PASSWORD` (padrão nenhuma) são opcionais.

## O que aparece na tela

Sem `RAL_REDIS_HOST`:

```
Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or Valkey server. Nothing was connected.
```

Com um Redis ou Valkey:

```
Connected to 127.0.0.1:6380
received on demo:news: news number 1
received on demo:news: news number 2
received on demo:news: news number 3
```

## Depois

Guia: [Redis e Valkey](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis). Antes: [RedisExample](../RedisExample). Parecido: [HubRedisExample](../HubRedisExample) usa o pub/sub para ligar as instâncias de um hub WebSocket.
