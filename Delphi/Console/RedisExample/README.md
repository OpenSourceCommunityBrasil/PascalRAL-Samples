# RedisExample

O cliente do Redis e do Valkey (dois servidores de dados em memória, compatíveis, usados como cache, contador e fila) com o `TRALRedisClient` do PascalRAL 2.0. Use para guardar e ler valores com tempo de vida, contar, e juntar muitos comandos num *pipeline* (todos enviados de uma vez, com as respostas lidas juntas), o que evita esperar uma ida e volta de rede por comando.

## Passo a passo

1. O cliente: `Host`, `Port` e `Password`; `Ping` confere que o servidor responde.
2. Os comandos: `SetValue` grava um texto com tempo de vida em milissegundos, `GetValue` lê e `TimeToLive` diz quanto resta; `Increment` é um contador atômico; `HashSet` e `HashGetAll` guardam e leem um *hash* (um conjunto de campos sob uma chave).
3. O pipeline: `NewPipeline`, `Pipe.Add([...])` por comando e `Execute`, que devolve a lista de respostas. O programa mede 1000 `INCR` um a um e os mesmos 1000 no pipeline.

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

Com um Valkey local (os tempos mudam de máquina para máquina):

```
Connected to 127.0.0.1:6380
Commands
  demo:greeting = hello, lives 58345 ms more
  visits: 1
  demo:customer:42 = name=Ana,city=Recife
Pipeline
  1000 INCR one by one: 38 ms
  1000 INCR in one pipeline: 3 ms, last value 2000
```

## Depois

Guia: [Redis e Valkey](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis). Seguintes: [RedisStoreExample](../RedisStoreExample) (o Redis como armazém compartilhado dos plugins), [RedisPubSubExample](../RedisPubSubExample) (publicar e assinar), [HubRedisExample](../HubRedisExample) (o hub WebSocket sobre o Redis).
