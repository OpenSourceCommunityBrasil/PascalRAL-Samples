# RequestLimitsExample

Tamanho máximo do corpo de um pedido (`TRALLimitsPlugin.MaxRequestSize`): acima dele o
pedido leva 413 antes de qualquer tratador ou decodificador. Use em toda API que
recebe corpo de quem não é de confiança. Com 0 (padrão) não há limite.

## Passo a passo

1. `TRALLimitsPlugin` com `MaxRequestSize := 1024`. Um POST de 100 bytes passa (200); um
   de 5000 bytes leva 413.

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta, pois o limite não depende de rede.

O limite vale para os bytes que chegam. Um corpo repetitivo, comprimido, chegaria pequeno e passaria. Por isso a chamada de teste (a "sonda", um cliente do próprio programa) manda o corpo sem compressão, com `CompressType := ctNone`.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
body of 100 bytes -> 200
body of 5000 bytes -> 413
```

## Depois

Guias: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximo: [SecurityHeadersExample](../SecurityHeadersExample).
