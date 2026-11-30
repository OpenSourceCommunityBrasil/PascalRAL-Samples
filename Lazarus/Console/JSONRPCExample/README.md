# JSONRPCExample

*JSON-RPC 2.0* é um protocolo em que o cliente chama um procedimento do servidor pelo nome, com os parâmetros em JSON, e recebe um resultado ou um erro com código. É uma boa escolha quando a operação é uma *ação* (`soma`, `enviarEmail`) e não um recurso com URL e verbo. O `TRALJSONRPCModule` (pacote `RALModuleJSONRPCPackage`) atende numa só rota POST e o `TRALJSONRPCClient` chama. Várias chamadas num só POST (lote): [JSONRPCBatchExample](../JSONRPCBatchExample). Um objeto inteiro exposto por RTTI (só Delphi): [JSONRPCObjectExample](../../../Delphi/Console/JSONRPCObjectExample).

## Passo a passo

1. O módulo atende `POST /rpc` (`Path` troca o caminho): `Module.Server := Servidor`. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
2. Os métodos, com `Methods.AddMethod(nome, método)`: `sum` (dois `jptInteger`), `greeting` (um `jptString`), `now` (sem parâmetros) e `fail`, que levanta `ERALJSONRPCError.CreateRPC(-1, 'Insufficient funds', '{"balance": 10}')`. Com parâmetros declarados, o RAL confere quantidade e tipos antes do método e responde *Invalid params* (-32602). `ARequest.Param('a')` lê o parâmetro por nome ou por posição (`{"a":2,"b":3}` ou `[2,3]`) e a resposta vai em `AResult.SetXxx`. Uma *notificação* (chamada sem `id`) não tem resposta: `ARequest.IsNotification` a reconhece. Os métodos rodam nas threads do servidor: não escreva no console de dentro deles.
3. O cliente: um `TRALClient` com o endereço e um `TRALJSONRPCClient` sobre ele. `Call` recebe os parâmetros e devolve o resultado como `TRALJSON` (que é seu para liberar), `CallText` faz o mesmo em texto JSON e `Notify` envia uma notificação. Um erro do servidor volta como `ERALJSONRPCError`, com `Code`, `Message` e `Data`.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleJSONRPCPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute o projeto (`RALJSONRPCExample.dpr` no Delphi, `ralJSONRPCExample.lpi` no Lazarus). O programa sobe o servidor na porta 8000, chama a si mesmo e sai. Com `--serve` ele fica no ar até o ENTER, para testar de fora:

```
curl -X POST http://localhost:8000/rpc -H "Content-Type: application/json" -d '{"jsonrpc": "2.0", "method": "sum", "params": {"a": 2, "b": 3}, "id": 1}'
```

No Windows (`cmd`), troque as aspas simples por duplas e escape as internas (`-d "{\"jsonrpc\": \"2.0\", ...}"`). A resposta é `{"jsonrpc":"2.0","result":5,"id":1}`; uma notificação (sem `id`) recebe 204 sem corpo.

## O que aparece na tela

```
JSON-RPC at http://localhost:8000/rpc
sum(2, 3)        = 5
sum([10, 20])    = 30
greeting         = "Hello, Maria!"
now              = "2026-11-30T03:32:42"
fail             = error -1 "Insufficient funds" data {"balance":10}
sum("x", 1)      = error -32602 "Invalid params"
notification     = sent, the server counted 1
```

## Depois

Guia: [JSON-RPC 2.0](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc). O lote: [JSONRPCBatchExample](../JSONRPCBatchExample). O mesmo protocolo é a base do [MCPExample](../MCPExample).
