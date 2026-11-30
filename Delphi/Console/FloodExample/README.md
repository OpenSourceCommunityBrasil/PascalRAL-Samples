# FloodExample

Bloqueio de quem manda pedidos demais, perto demais um do outro
(`TRALFloodPlugin`). O pedido que chega antes de `Interval` milissegundos depois do
anterior do mesmo endereço leva 403. Use contra rajadas de um cliente só. Para cotas
por janela de tempo (tantos pedidos por minuto) use o `TRALRateLimitPlugin`, mostrado no
[OperationsExample](../OperationsExample).

## Passo a passo

1. `TRALFloodPlugin` com `Interval := 300`. O primeiro pedido passa (200); o segundo,
   logo depois, é recusado (403). O motor InProc (liga cliente e servidor no mesmo
   processo, sem porta) diz que todo pedido vem de `127.0.0.1`.
2. Esperando o intervalo passar, o mesmo endereço volta a ser atendido (200).

O servidor é o do [ConsoleApplication](../ConsoleApplication); o programa pede `ping` e imprime o status.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
first request -> 200
right after it -> 403
after 400 ms -> 200
```

## Depois

Guias: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Operação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) (rate limit). Próximos: [BruteForceExample](../BruteForceExample), [RequestLimitsExample](../RequestLimitsExample).
