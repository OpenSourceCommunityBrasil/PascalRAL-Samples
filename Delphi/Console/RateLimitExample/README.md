# RateLimitExample

O `TRALRateLimitPlugin` conta os pedidos de cada cliente (por IP, por padrão) numa janela de tempo e, passado o limite, responde 429 com `Retry-After`. Use contra abuso e para proteger rotas caras. O servidor roda na memória (InProc).

## Passo a passo

1. `Limit := 3` pedidos por `Window := 60000` ms (um minuto), por IP; `Rules.AddRule` aperta uma rota só.
2. Quatro pedidos: o quarto recebe 429 e o `Retry-After` diz em quantos segundos tentar de novo.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginTrafficPackage`; abra `RALRateLimitExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralplugintrafficpackage`; abra `ralRateLimitExample.lpi` e execute (ou `lazbuild ralRateLimitExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
request 1: 200
request 2: 200
request 3: 200
request 4: 429  Retry-After: 24
```

## Depois

Próximo: [ClientRetryExample](../ClientRetryExample) (o cliente que respeita o `Retry-After`). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
