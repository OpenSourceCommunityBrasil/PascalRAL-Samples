# PoolFetchExample

O pool de conexões do `TRALDBModule` também serve ao código da aplicação: `FetchQuery` entrega uma query pronta, `FetchConnection` entrega a conexão já aberta, e `Dismiss` devolve qualquer uma das duas. São os componentes da própria biblioteca (FireDAC no Delphi, sqldb no Lazarus). Use numa rota sua, num job ou em qualquer thread que precise do banco. Não precisa de servidor.

## Passo a passo

1. O `TRALDBModule` guarda o banco (um SQLite, criado ao lado do executável e apagado no fim) e o pool: `PoolOptions.Enabled := True`, até 5 conexões.
2. `FetchConnection` com o cast para a classe da biblioteca: uma transação com dois comandos e o `Commit`. O `Dismiss`, no `finally`, desfaz o que não teve `Commit` e devolve a conexão. Ela é do pool: não a libere.
3. `FetchQuery` com o cast: um `ExecSQL`, que grava sem `Commit`, e um `Open`. O `Dismiss` fecha a query, libera o objeto e devolve a conexão: não chame `Free` nela.
4. Mais dez queries, uma depois da outra: o contador mostra que a mesma conexão serviu todas.

## Como rodar

Delphi: pacotes `PascalRAL`, `RALDBPackage`, `RALDBFireDACPackage`; abra `RALPoolFetchExample.dproj` e execute. O SQLite vai dentro do executável.
Lazarus: pacotes `raldbpackage`, `raldbsqldbpackage`; abra `ralPoolFetchExample.lpi` e execute (ou `lazbuild ralPoolFetchExample.lpi`). Precisa da biblioteca do SQLite: `sqlite3.dll` ao lado do executável no Windows, `libsqlite3.so.0` no Linux (o caminho está em `LibLocation`).

## O que aparece na tela

```
after the connection: in use 0, free 1, opened so far 1
  1 pen
  2 notebook
with the query: in use 1, free 0, opened so far 1
after ten queries: in use 0, free 1, opened so far 1
```

## Depois

Próximo: [JobQueueDBExample](../JobQueueDBExample). Guia: [DBWare](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware).
