# RedisSentinelEventsExample

Os eventos de um grupo Sentinel: avisar quando o master troca e quando uma instância é vista fora do ar ou de volta. Com `Active` ligado o `TRALRedisSentinel` mantém uma conexão assinada nos eventos dos Sentinels (e passa para outro Sentinel se o dela cai).

## Passo a passo

1. Configure os Sentinels como no [RedisSentinelExample](../RedisSentinelExample) e ligue os três eventos: `OnMasterSwitch` (endereço velho e novo), `OnInstanceDown` (`+sdown`, `+odown`) e `OnInstanceUp`.
2. `Active := True` abre a conexão de eventos; o programa fica ouvindo `RAL_SENTINEL_SECONDS` segundos (padrão 60).
3. Enquanto ele ouve, pare o master do grupo (ou peça `SENTINEL FAILOVER <grupo>` a um Sentinel): as linhas aparecem na ordem em que o Sentinel decide.

Os eventos chegam numa thread do componente; numa tela use `SynchronizeEvents`.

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

Com um grupo local, matando o master durante a escuta:

```
Master now: 127.0.0.1:6390
Listening for 60 s; stop the master or ask SENTINEL FAILOVER...
down: +sdown 127.0.0.1:6390
down: +odown ralgrp
master switch: 127.0.0.1:6390 -> 127.0.0.1:6392
Master switches: 1, +sdown: 1, +odown: 1
```

## Depois

Guia: [Alta disponibilidade com Sentinel](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis-sentinel). Antes: [RedisSentinelExample](../RedisSentinelExample).
