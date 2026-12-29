# LogLevelExample

Cada linha do `TRALLogPlugin` tem um nível, do mais grave ao menos grave: `llCritical`, `llError`, `llWarning`, `llInfo`, `llVerbose` e `llDebug`. A aplicação escreve as suas mensagens com o nível que quiser, e a propriedade `Level` diz até qual deles sai. Use para deixar as mensagens de diagnóstico no código e só ligá-las quando precisar. O servidor roda na memória (InProc).

## Passo a passo

1. O log: `Format := lfText` (data, nível e texto), `Console := True` e `Level := llInfo`, que é o padrão. Verbose e debug ficam de fora.
2. `Log.Log(llInfo, 'starting')` escreve uma mensagem da aplicação, dentro ou fora de um pedido.
3. O handler escreve as suas linhas, com os argumentos de um `Format`. A de debug não sai, porque está abaixo do `Level`.
4. O nível da linha de um pedido vem do status: 200 é info, 404 é warning, 500 é error.
5. `Level := llDebug` muda o filtro com o servidor no ar: o mesmo pedido agora mostra a linha de debug.
6. Ao liberar o plugin, o que ainda estava na fila é escrito.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginObservabilityPackage`; abra `RALLogLevelExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralpluginobservabilitypackage`; abra `ralLogLevelExample.lpi` e execute (ou `lazbuild ralLogLevelExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
2026-12-29T03:59:58.452Z [    INFO] starting
2026-12-29T03:59:58.452Z [ WARNING] order 42: only 1 in stock
2026-12-29T03:59:58.452Z [    INFO] 127.0.0.1 - GET /order 200 8 0ms
2026-12-29T03:59:58.452Z [ WARNING] 127.0.0.1 - GET /missing 404 202 0ms
2026-12-29T03:59:58.452Z [   DEBUG] order 42: reading the stock
2026-12-29T03:59:58.452Z [ WARNING] order 42: only 1 in stock
2026-12-29T03:59:58.452Z [    INFO] 127.0.0.1 - GET /order 200 8 0ms
```

## Depois

Antes: [LogExample](../LogExample) (o log dos pedidos). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
