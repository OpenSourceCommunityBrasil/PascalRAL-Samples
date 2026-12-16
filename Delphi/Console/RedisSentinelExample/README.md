# RedisSentinelExample

O Redis (ou o Valkey) em alta disponibilidade: um **Sentinel** é um processo que vigia o master de um grupo e, quando ele cai, promove uma réplica. Com o `TRALRedisSentinel` o `TRALRedisClient` não precisa saber o endereço do master: pergunta aos Sentinels e conecta onde ele está.

## Passo a passo

1. O componente: `Sentinels` (um `host:porta` por item), `MasterName` (o nome do grupo no `sentinel.conf`) e `Password` (a dos Sentinels).
2. `MasterAddress` diz onde o master está agora e `Replicas` lista as réplicas saudáveis.
3. O cliente: `Redis.Sentinel := Sentinel` no lugar de `Host`/`Port`; `Password` é a dos nós de dados. Escreve e lê pelo master, e `Stats` conta as trocas de master e as repetições do cliente.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALStoreRedisPackage`. É preciso um grupo Sentinel (um master, ao menos duas réplicas e três Sentinels) que **você** subiu: o programa nunca se conecta a nada que você não indicou. Sem compose: são seis processos locais, por exemplo três `redis-server` (portas 6390 a 6392, o segundo e o terceiro com `--replicaof 127.0.0.1 6390`) e três `redis-server sentinel.conf --sentinel` (portas 26390 a 26392, cada um com `sentinel monitor ralgrp 127.0.0.1 6390 2`), todos com `requirepass`/`sentinel auth-pass` quando houver senha. Em Sentinel, `sentinel announce-ip` e `replica-announce-ip` precisam ser um endereço que o programa alcança.

```
export RAL_SENTINEL=127.0.0.1:26390,127.0.0.1:26391,127.0.0.1:26392
export RAL_SENTINEL_MASTER=ralgrp RAL_SENTINEL_PASSWORD=... RAL_REDIS_PASSWORD=...
```

No Windows (`cmd`), `set` em vez de `export`, uma variável por linha. `RAL_SENTINEL_MASTER` (padrão `ralgrp`), `RAL_SENTINEL_PASSWORD` e `RAL_REDIS_PASSWORD` (padrão nenhuma) são opcionais: **são duas senhas**, a dos Sentinels e a dos nós de dados. Sem `RAL_SENTINEL` o programa diz o que falta e sai com código 0.

## O que aparece na tela

Sem `RAL_SENTINEL`:

```
Set RAL_SENTINEL (host:port,host:port,...) to the Sentinels of a Redis or Valkey group, and RAL_SENTINEL_MASTER (default ralgrp), RAL_SENTINEL_PASSWORD, RAL_REDIS_PASSWORD. Nothing was connected.
```

Com um grupo local (os endereços mudam):

```
Master: 127.0.0.1:6390
Replicas: 127.0.0.1:6391,127.0.0.1:6392
demo:sentinel = written through the master
Master switches seen: 0, failover retries by the client: 0
```

## Depois

Guia: [Alta disponibilidade com Sentinel](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis-sentinel). Seguintes: [RedisSentinelEventsExample](../RedisSentinelEventsExample) (os eventos do Sentinel), [RedisReplicaReadExample](../RedisReplicaReadExample) (ler das réplicas). O cliente simples: [RedisExample](../RedisExample).
