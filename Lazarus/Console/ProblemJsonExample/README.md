# ProblemJsonExample

Com `ErrorFormat := efProblemJSON`, todo erro que o próprio RAL monta (404, 405, 429, 500...) sai no JSON da RFC 9457 (`application/problem+json`), que front-ends e gateways leem de um jeito só. O `ExceptionMap` faz uma classe de exceção sua virar o status certo em vez de 500. O servidor roda na memória (InProc).

## Passo a passo

1. `ErrorFormat := efProblemJSON` no servidor.
2. `ExceptionMap.AddMapping` liga `EValidation` ao 422 (o `title` vem do mapeamento; o texto da exceção só aparece com `HideErrorDetails` desligado).
3. Três jeitos de receber um problema: uma exceção, `AResponse.AnswerProblem` com o detalhe, e uma rota que não existe.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`; abra `RALProblemJsonExample.dproj` e execute.
Lazarus: pacotes `inprocral`; abra `ralProblemJsonExample.lpi` e execute (ou `lazbuild ralProblemJsonExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
validate -> 422 application/problem+json; charset=utf-8
   {"type":"about:blank","title":"Invalid data","status":422,"detail":"Internal Server Error","instance":"/validate"}
customer -> 404 application/problem+json; charset=utf-8
   {"type":"about:blank","title":"Not Found","status":404,"detail":"customer 7 does not exist","instance":"/customer"}
nothing -> 404 application/problem+json; charset=utf-8
   {"type":"about:blank","title":"Not Found","status":404,"instance":"/nothing"}
```

## Depois

Próximo: [TraceExample](../TraceExample) (o `traceId` também entra no problema). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
