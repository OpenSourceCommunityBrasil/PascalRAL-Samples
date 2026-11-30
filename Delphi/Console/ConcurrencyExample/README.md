# ConcurrencyExample

Teto de pedidos simultâneos (`TRALConcurrencyPlugin`): acima de `MaxConcurrent` o
pedido espera até `MaxQueueWait` ms por uma vaga (um lugar entre os pedidos em andamento) e, sem ela, leva 503 com
`Retry-After` (um cabeçalho que diz ao cliente quantos segundos esperar antes de tentar de novo). Protege o servidor de se afogar em trabalho; a vaga volta quando o
pedido termina.

## Passo a passo

1. `TRALConcurrencyPlugin` com `MaxConcurrent := 1`, `MaxQueueWait := 100` e
   `RetryAfter := 2`.
2. Uma thread (uma linha de execução paralela do programa) pede a rota `slow` (800 ms) e segura a única vaga. O programa espera 200 ms para dar tempo de a thread lenta pegar a vaga; o pedido normal feito
   nesse meio tempo leva 503 com `Retry-After: 2`.
3. Terminada a rota lenta, o mesmo pedido passa (200).

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta, e as duas chamadas simultâneas
são duas threads do mesmo programa.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
while /slow runs -> 503, Retry-After: 2
after /slow ended -> 200
```

## Depois

Guias: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximo: [JSONBodyExample](../JSONBodyExample).
