# OperationsExample

O `TRALHealthPlugin` dá ao servidor duas rotas para quem o vigia: `/health/live` (o processo está de pé; o orquestrador, como Kubernetes ou Docker, decide se reinicia) e `/health/ready` (roda as verificações: 200 se todas passam, 503 se uma falha; o balanceador decide se manda pedidos). É o primeiro que um servidor em produção precisa. O servidor roda na memória (motor InProc), sem abrir porta.

## Passo a passo

1. O plugin recebe uma verificação (`Checks.AddCheck`), um método que diz `AHealthy` e, se falhou, o motivo em `AOutput`. `/health/live` não precisa de nenhuma.
2. Com tudo funcionando, as duas rotas respondem 200.
3. A verificação passa a falhar: `/health/ready` vira 503 e mostra o motivo; `/health/live` continua 200.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginObservabilityPackage`; abra `RALOperationsExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralpluginobservabilitypackage`; abra `raloperationsexample.lpi` e execute (ou `lazbuild raloperationsexample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
health/live -> 200  {"status":"pass"}
health/ready -> 200  {"status":"pass","checks":{"database":[{"status":"pass"}]}}
health/live -> 200  {"status":"pass"}
health/ready -> 503  {"status":"fail","checks":{"database":[{"status":"fail","output":"database is down"}]}}
```

## Depois

Os outros recursos de operação têm um exemplo cada: [LogExample](../LogExample), [ProblemJsonExample](../ProblemJsonExample), [RateLimitExample](../RateLimitExample), [ResponseCacheExample](../ResponseCacheExample), [MetricsExample](../MetricsExample), [TraceExample](../TraceExample) e [ClientRetryExample](../ClientRetryExample). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
