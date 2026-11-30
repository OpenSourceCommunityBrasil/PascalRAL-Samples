# JSONRPCBatchExample

Um *lote* (*batch*) do JSON-RPC 2.0 manda várias chamadas num só POST e recebe as respostas numa só resposta: menos idas e vindas pela rede. O servidor não precisa de nada para isso (o `TRALJSONRPCModule` lê o array e responde cada chamada; um lote tem no máximo `MaxBatch` chamadas, 1000 por padrão, e conta como **um** pedido para os plugins); o cliente junta as chamadas num `TRALJSONRPCBatch`. O módulo e o cliente simples estão no [JSONRPCExample](../JSONRPCExample); aqui tudo roda na memória (motor InProc), sem porta.

## Passo a passo

1. `Cliente.NewBatch` abre o lote; cada `Call(método, parâmetros)` devolve a **posição** da chamada, para ler a resposta depois (`Notify` entra no lote como chamada sem resposta).
2. `Send` faz um único POST com todas as chamadas.
3. As respostas por posição: `Value(posição)` para o resultado, `ErrorCode` e `ErrorMessage` para o erro de cada chamada. Uma chamada com erro não derruba as outras: aqui `greeting` sem parâmetros dá *Invalid params* (-32602), `fail` dá o erro do método e `sum` responde 15.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleJSONRPCPackage` e o motor `InProcRAL` (`inprocral` no Lazarus). Compile e execute o projeto (`RALJSONRPCBatchExample.dpr` no Delphi, `ralJSONRPCBatchExample.lpi` no Lazarus).

## O que aparece na tela

```
sum      = 15
greeting = error -32602 Invalid params
fail     = error -1 Insufficient funds
```

## Depois

Guia: [JSON-RPC 2.0](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc). O módulo e o cliente passo a passo: [JSONRPCExample](../JSONRPCExample).
