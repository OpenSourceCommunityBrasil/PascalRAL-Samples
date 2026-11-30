# TraceExample

O `TRALTracePlugin` lê o `traceparent` (W3C Trace Context) do pedido, ou começa um rastreio, põe o id em `ARequest.TraceId` e responde `traceresponse`. O log JSON e o problem+json levam o mesmo id, e um `TRALClient` chamado dentro do handler manda o `traceparent` adiante. O servidor roda na memória (InProc).

## Passo a passo

1. O plugin, sem exportar nada (`ExportURL` mandaria os spans a um coletor OpenTelemetry).
2. Um chamador que já tem rastreio (`traceparent` no pedido): o servidor continua o mesmo id.
3. Um chamador sem rastreio: o servidor começa um novo.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginObservabilityPackage`; abra `RALTraceExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralpluginobservabilitypackage`; abra `ralTraceExample.lpi` e execute (ou `lazbuild ralTraceExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
with traceparent: handled in trace 4bf92f3577b34da6a3ce929d0e0e4736
   traceresponse: 00-4bf92f3577b34da6a3ce929d0e0e4736-f97de50e5f46acca-01
without: handled in trace 41aa6ea72c7b742e5c788da30e51c61e
   traceresponse: 00-41aa6ea72c7b742e5c788da30e51c61e-a79d69d5ad090588-01
```

## Depois

Próximo: [LogExample](../LogExample) (formato JSON, com `trace_id`) e [ProblemJsonExample](../ProblemJsonExample). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
