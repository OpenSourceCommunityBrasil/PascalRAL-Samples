# RedisStoreExample

O `TRALRedisStore` é o armazém de chave e valor (`TRALKeyValueStore`) que os plugins do RAL usam para o que vários servidores precisam dividir: o contador do limite de pedidos, um cache, uma sessão. Na memória (`TRALMemoryStore`) cada servidor teria o seu; no Redis todos enxergam as mesmas chaves, e o limite vale para o conjunto, não para cada servidor. O exemplo faz dois armazéns, como dois servidores atrás de um balanceador teriam, contarem o mesmo cliente.

## Passo a passo

1. O cliente do Redis (`TRALRedisClient`: `Host`, `Port`, `Password`).
2. Dois `TRALRedisStore` com o mesmo `Client` e o mesmo `KeyPrefix` (o texto posto antes de cada chave, para o RAL não esbarrar nas chaves de outro programa).
3. `Increment(chave, quantidade, vida)` soma e devolve o novo valor; é atômico no servidor e a chave expira sozinha (aqui em 60 s). Os dois armazéns pedem 4 vezes cada um: oito pedidos, limite cinco.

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
8 requests on two servers, 5 allowed (the limit is 5)
```

## Depois

Guia: [Redis e Valkey](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis). Antes: [RedisExample](../RedisExample) (os comandos). Parecido: [HubRedisExample](../HubRedisExample).
