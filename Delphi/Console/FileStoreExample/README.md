# FileStoreExample

Um *store* chave-valor guarda pares nome/valor com prazo de validade. O `TRALFileStore` (unit `RALKeyValueStore`, pacote `PascalRAL`) grava um arquivo por chave numa pasta; por isso vários processos ou servidores da mesma máquina dividem o mesmo store. É nele que sessões web, limite de pedidos e cache guardam o estado quando você quer que ele sobreviva ao processo ou seja comum a vários. Para um só processo que pode perder tudo ao parar, o `TRALMemoryStore` tem os mesmos métodos; entre máquinas, o `TRALRedisStore` (veja o [RedisStoreExample](../RedisStoreExample)).

## Passo a passo

1. A pasta: `Folder` (uma pasta relativa é a do executável). Dois `TRALFileStore` apontando para ela fazem o papel de dois processos.
2. `Put` e `Get`: o que um grava, o outro lê.
3. O prazo (TTL), em milissegundos, no terceiro argumento de `Put`: `TimeToLive` diz quanto falta e, depois dele, `Get` não acha mais a chave.
4. `Increment`: soma atômica entre processos, o contador de um limite de pedidos.
5. `Delete` e `Clear`.

## Como rodar

Pacote: `PascalRAL`. Compile e execute o projeto (`RALFileStoreExample.dpr` no Delphi, `ralFileStoreExample.lpi` no Lazarus). Não abre porta nem precisa de motor. O programa cria a pasta `ralfilestoreexample` ao lado do executável e esvazia as chaves ao terminar.

## O que aparece na tela

```
B reads greeting = hello
token lives TRUE
after 400 ms, B finds token: FALSE
hits = 3
A deletes greeting: TRUE
B finds greeting: FALSE
```

## Depois

Guia: [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao), seção "Os stores". O store guardando sessões web: [WebSessionExample](../WebSessionExample); o mesmo no Redis: [RedisStoreExample](../RedisStoreExample).
