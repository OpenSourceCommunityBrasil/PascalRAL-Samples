# ProxyExample

Um **proxy reverso**: um servidor na frente recebe os pedidos e os reparte entre vários servidores atrás dele (o **upstream**), tira da roda o que cair e guarda estatística. Use para escalar uma API em mais de um processo ou máquina, e para trocar um servidor sem derrubar o serviço.

## Passo a passo

1. `TRALUpstream` é o grupo de servidores de trás: `Servers.AddServer(url)` para cada um e `Policy := lpRoundRobin` (um de cada vez, em rodízio; existem também menos conexões, hash por IP e outras).
2. A verificação ativa de saúde (`HealthCheck`) pergunta `/health` de tempos em tempos: um servidor que não responde sai da roda e volta quando responder de novo.
3. `TRALProxyModule.Rules.AddRule('/api', Grupo)` manda `/api` para o grupo; com `StripPrefix := True`, `/api/who` chega ao servidor de trás como `/who`.
4. `StatsPath := '/proxy/stats'` publica a estatística em JSON (acrescente `?format=prometheus` para o formato do Prometheus).

Tudo roda num processo só para você ver: os servidores A e B nas portas 8101 e 8102, o proxy na 8100 e um cliente que pergunta. Depois de quatro respostas em rodízio, o B é parado: o pedido seguinte já responde só pelo A, sem erro para quem chama. Para ver o IP real do cliente atrás de um proxy, veja o [ForwardedExample](../ForwardedExample).

## Como rodar

Pacotes: `PascalRAL`, `RALModuleProxyPackage` e o motor (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Compile e execute; o programa sai sozinho. Os fundamentos do servidor estão no [ConsoleApplication](../ConsoleApplication).

## O que aparece na tela

```
GET /api/who -> 200 server A
GET /api/who -> 200 server B
GET /api/who -> 200 server A
GET /api/who -> 200 server B
stopping B...
GET /api/who -> 200 server A
GET /api/who -> 200 server A
GET /proxy/stats -> 200 {"api":[{"url":"http://127.0.0.1:8101","available":true,"active":0,"requests":4,"errors":0,"p50_ms":0,"p95_ms":0,"p99_ms":0},{"url":"http://127.0.0.1:8102","available":false,"active":0,"requests":2,"errors":0,"p50_ms":0,"p95_ms":0,"p99_ms":0}]}
```

## Depois

Guia: [Balanceador e proxy reverso](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador). Vizinhos: [ForwardedExample](../ForwardedExample) (o IP real do cliente atrás de um proxy) e o cenário [RALProxy](../RALProxy) (uma aplicação de proxy completa).
