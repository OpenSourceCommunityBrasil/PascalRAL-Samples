# ResponseCacheExample

O `TRALResponseCachePlugin` guarda as respostas 200 de GET das rotas de `CacheRoutes` por alguns segundos e responde delas (`X-Cache: HIT`) sem rodar o handler. Toda resposta GET ganha também um `ETag`: o cliente que pergunta de novo com `If-None-Match` recebe 304, sem corpo. Um pedido com `Authorization` ou cookie nunca usa o cache. O servidor roda na memória (InProc).

## Passo a passo

1. `CacheRoutes.AddRoute('/products', 30)`: a rota fica 30 segundos no cache.
2. Duas chamadas: a primeira roda o handler (`MISS`); a segunda vem do cache (`HIT`), e o contador do handler não anda.
3. O mesmo pedido com `If-None-Match` do `ETag` recebido: 304.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginCachePackage`; abra `RALResponseCacheExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralplugincachepackage`; abra `ralResponseCacheExample.lpi` e execute (ou `lazbuild ralResponseCacheExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
call 1: 200  X-Cache: MISS  {"products":["coffee","bread"],"handler_calls":1}
call 2: 200  X-Cache: HIT  {"products":["coffee","bread"],"handler_calls":1}
with If-None-Match: 304
```

## Depois

Próximo: [RateLimitExample](../RateLimitExample). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
