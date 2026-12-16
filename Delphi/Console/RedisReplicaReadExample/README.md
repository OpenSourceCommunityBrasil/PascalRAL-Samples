# RedisReplicaReadExample

Ler das réplicas para tirar leitura do master. Com `ReadMode := rrmReplica` (ou `rrmReplicaPreferred`, que volta ao master se nenhuma réplica atende) os comandos de leitura vão para as réplicas que o Sentinel indica, em rodízio; as escritas continuam no master.

## Passo a passo

1. Configure o Sentinel e ligue o cliente a ele, como no [RedisSentinelExample](../RedisSentinelExample).
2. Escreva uma chave (vai ao master) e espere a réplica copiá-la: a replicação é assíncrona, então uma réplica pode estar um instante atrás.
3. `ReadMode := rrmReplicaPreferred` e leia 20 vezes: `Stats.ReplicaReads` conta as respostas de réplicas e `Stats.ReplicaFallbacks` as leituras que caíram no master.

Só os comandos de leitura (`GetValue`, `HashGet`, `HashGetAll`, `ListRange`, `SetMembers`, `Exists`, `TimeToLive`) vão para réplicas; `Command`, scripts, pipelines e transações vão sempre ao master.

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

Com um grupo local:

```
20 reads, 20 found; 20 answered by a replica, 0 fell back to the master
```

## Depois

Guia: [Alta disponibilidade com Sentinel](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis-sentinel). Antes: [RedisSentinelExample](../RedisSentinelExample).
