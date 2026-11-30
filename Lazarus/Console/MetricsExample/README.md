# MetricsExample

O `TRALMetricsPlugin` responde em `/metrics` no formato de texto do Prometheus: pedidos por método, rota e status, a duração (histograma) e quantos estão em andamento. A rota é o padrão (`/users/:id`), nunca a URL, para não criar uma série por id. O servidor roda na memória (InProc).

## Passo a passo

1. O plugin se liga ao servidor e passa a responder `/metrics` (`Path` muda o caminho).
2. Tráfego: dois ids na mesma rota.
3. Lê-se o `/metrics` como o Prometheus faria; o programa mostra só o contador, que tem uma série para os dois ids.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginObservabilityPackage`; abra `RALMetricsExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralpluginobservabilitypackage`; abra `ralMetricsExample.lpi` e execute (ou `lazbuild ralMetricsExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
ral_http_requests_total{method="GET",route="/users/:id",status="200"} 2
```

## Depois

Próximo: [TraceExample](../TraceExample). `PhaseTimes := True` acrescenta o tempo antes, durante e depois do handler (página Desempenho da wiki). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
