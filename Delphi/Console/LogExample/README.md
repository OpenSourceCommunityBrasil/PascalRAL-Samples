# LogExample

O `TRALLogPlugin` escreve uma linha por pedido, quando a resposta já está pronta (então a linha sabe status, bytes e tempo). Use para saber quem chamou o quê. A linha só entra numa fila: uma thread do log escreve no console e no arquivo, e ao liberar o plugin o que sobrou é escrito. O servidor roda na memória (InProc).

## Passo a passo

1. O plugin: `Format := lfJSON` (também há `lfCommon`, `lfCombined` e `lfText`) e `Console := True` (`FileName` grava num arquivo, com rotação por `MaxFileSize`). Liga-se ao servidor com `Server`.
2. Dois pedidos: um que acha a rota e um sem rota. Os dois entram no log (a rota do segundo é `unmatched`).
3. Ao liberar o plugin, as linhas que ainda estavam na fila são escritas antes de o programa terminar.

## Como rodar

Delphi: pacotes `PascalRAL`, `InProcRAL`, `RALPluginObservabilityPackage`; abra `RALLogExample.dproj` e execute.
Lazarus: pacotes `inprocral`, `ralpluginobservabilitypackage`; abra `ralLogExample.lpi` e execute (ou `lazbuild ralLogExample.lpi`).
Não abre porta nem precisa de rede.

## O que aparece na tela

```
{"time":"2026-11-30T06:17:09.544Z","level":"info","remote":"127.0.0.1","method":"GET","path":"/hello","route":"/hello","status":200,"bytes":5,"duration_ms":0.03,"user":"-","user_agent":"RALClient 2.0.0; Engine InProc 1.0"}
{"time":"2026-11-30T06:17:09.545Z","level":"warning","remote":"127.0.0.1","method":"GET","path":"/missing","route":"unmatched","status":404,"bytes":202,"duration_ms":0.04,"user":"-","user_agent":"RALClient 2.0.0; Engine InProc 1.0"}
```

## Depois

Próximo: [LogLevelExample](../LogLevelExample) (mensagens suas, com nível), [MetricsExample](../MetricsExample) e [TraceExample](../TraceExample) (o `trace_id` do log vem do rastreio). Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao).
