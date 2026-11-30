# JobQueueDBExample

A fila de jobs (`TRALJobQueue`) pode guardar os jobs numa tabela de um banco (`TRALJobDBStore`, pacote `RALHostingJobQueueDBPackage`) em vez de memória ou de uma pasta. Um *job* é uma tarefa pequena (aqui, enviar um e-mail) que fica na fila até um trabalhador executá-la. Use quando os jobs não podem se perder se o programa cair ou for reiniciado, ou quando vários processos ou máquinas dividem a mesma fila: o banco decide qual trabalhador pega cada job. Este exemplo usa SQLite (um banco que é um arquivo só, sem servidor).

## Passo a passo

1. O banco: um `TRALDBModule` (o mesmo do DBWare) aponta para o arquivo `jobs.db`, ao lado do executável. O acesso é pelo FireDAC no Delphi (a biblioteca de banco da Embarcadero; o SQLite já vem dentro do executável) ou pelo SQLDB no Lazarus (o acesso a bancos que vem com o Free Pascal; ele carrega a biblioteca `libsqlite3` em tempo de execução).
2. O store: `TRALJobDBStore` recebe o `DBModule` e o `TableName`. `Open` cria a tabela na primeira vez (`AutoCreate`).
3. A fila: `Queue.Store := Store` e um manipulador `mail` registrado com `Handlers.AddHandler`.
4. Tabela vazia: o programa enfileira 3 jobs com `Enqueue` e sai **sem** trabalhá-los.
5. Tabela com jobs: são os da execução anterior. O programa ativa a fila, espera esvaziar e sai.

## Como rodar

Pacotes: `PascalRAL`, `RALHostingJobQueuePackage`, `RALHostingJobQueueDBPackage`, `RALDBPackage` e o do acesso (`RALDBFireDACPackage` no Delphi, `raldbsqldbpackage` no Lazarus). No Lazarus no Linux é preciso ter a `libsqlite3`: o código usa o caminho fixo `/usr/lib/x86_64-linux-gnu/libsqlite3.so.0` (`DB.LibLocation`, sob `{$IFDEF LINUX}`). Se a sua distribuição a põe em outro lugar, troque esse caminho no fonte; no Windows o SQLDB procura a `sqlite3.dll` no PATH ou ao lado do executável.

**Rode o programa duas vezes.** A primeira enfileira, a segunda trabalha os jobs. Uma terceira vez enfileira de novo.

## O que aparece na tela

Primeira execução:

```
Enqueued 3 jobs and stopped. Run again.
```

Segunda execução (outro processo, mesmo `jobs.db`):

```
3 jobs found from a previous run
  working mail for user2@example.com
  working mail for user1@example.com
  working mail for user3@example.com
Queue empty.
```

A ordem dos três não é garantida: a fila não promete ordem entre jobs prontos.

## Depois

Guia: [Fila de jobs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fila-de-jobs). Para a fila em pasta, sem banco, veja o [JobQueueExample](../JobQueueExample).
