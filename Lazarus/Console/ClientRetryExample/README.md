# ClientRetryExample

O `TRALClient.Retry` repete a chamada quando a resposta é um status de `RetryOn` (padrão 408, 429, 502, 503 e 504), esperando `Delay` ms ou o `Retry-After` do servidor. Só repete métodos idempotentes (GET, PUT, DELETE...); POST e PATCH só com `RetryNonIdempotent`. O servidor roda na memória (InProc) e falha duas vezes a cada três.

## Passo a passo

1. Sem `Retry` (o padrão) a chamada é feita uma vez e o 503 volta.
2. `Retry.MaxAttempts := 3` e `Retry.Delay := 50`: o cliente insiste e a terceira tentativa dá certo.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`; abra `RALClientRetryExample.dproj` e execute.
Lazarus: pacotes `inprocral`; abra `ralClientRetryExample.lpi` e execute (ou `lazbuild ralClientRetryExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
without Retry: 503 after 1 call
with Retry: 200 it worked after 2 more calls
```

## Depois

Próximo: [RateLimitExample](../RateLimitExample) (o 429 com `Retry-After`). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
