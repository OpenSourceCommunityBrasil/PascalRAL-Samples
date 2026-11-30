# IPListExample

Lista negra e lista branca de endereços de cliente. A lista negra recusa com 403
os endereços que contém. A lista branca é uma lista de confiança: o endereço que
está nela passa livre, sem ser julgado pela lista negra (nem pelo brute force e pelo
flood). Use para barrar origens conhecidas ou liberar a rede interna.

## Passo a passo

1. `TRALBlackListPlugin` com `IPList`: o endereço na lista leva 403. O motor InProc (liga
   cliente e servidor no mesmo processo, sem porta) diz que todo pedido vem de `127.0.0.1`,
   então a chamada de teste (a "sonda": um cliente do próprio programa que pede `ping` só
   para ver o status) acende a lista sem rede.
2. `TRALWhiteListPlugin` com o mesmo endereço: o pedido passa (200) apesar da lista negra.
3. Tirando o endereço da lista branca, a lista negra volta a recusar.

O servidor em si é o do [ConsoleApplication](../ConsoleApplication); a sonda pede `ping` a cada passo e
imprime o status.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
no list yet -> 200
black list has 127.0.0.1 -> 403
also on the white list -> 200
off the white list -> 403
```

## Depois

Guias: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximos: [BruteForceExample](../BruteForceExample), [FloodExample](../FloodExample).
