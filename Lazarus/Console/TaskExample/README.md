# TaskExample

Uma **tarefa** (`TRALTask`) é um trabalho que roda em segundo plano, num pool de threads que todas as tarefas dividem, sem travar o programa. Use para encadear passos, cancelar um trabalho longo ou disparar vários ao mesmo tempo e esperar todos. É um programa de console sem servidor.

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. Uma tarefa é um procedimento (`OnExecute`). O que ela deixa em `Output` a próxima lê em `Input`.
2. Encadeie as tarefas com `Next` (ler, contar, relatar).
3. `Run` na primeira dispara a cadeia no pool; `WaitFor` na última espera a cadeia toda.
4. Cancelamento: `Cancel` marca a tarefa longa; ela vê `Cancelled` e para, e `OnCancel` avisa.
5. Várias ao mesmo tempo: cada uma com o seu `Input` em `Run(valor)`; `TRALTask.WaitAll` espera todas juntas.

## Como rodar

Pacotes: `PascalRAL` e `RALHostingTaskPackage`. Compile `RALTaskExample.dpr` (Delphi) ou `ralTaskExample.lpi` (Lazarus) e execute; o programa termina sozinho.

## O que aparece na tela

```
read: one two three four five
count: 5 words
report: the file has 5 words
long task: stopping at step 11
long task: cancelled
squares: 4 9 16
```

O passo em que a tarefa longa para (aqui, 11) varia um pouco de execução para execução.

## Depois

Guia: [Tarefas em segundo plano](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/tarefas).
