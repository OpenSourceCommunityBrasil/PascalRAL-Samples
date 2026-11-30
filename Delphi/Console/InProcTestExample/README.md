# InProcTestExample

Teste de integração **sem porta**: o servidor da aplicação roda em memória (`TRALInProcServer`) e um `TRALClient` fala com ele por um endereço `inproc://nome`. As rotas, os plugins e os módulos rodam como na rede; só os bytes não saem do processo. Use quando quiser testar a sua API sem depender de porta livre, firewall ou rede. O mesmo código cabe dentro de um teste do DUnitX, DUnit ou fpcunit.

## Passo a passo

1. O servidor tem um **nome** no lugar de uma porta (`ServerName := 'shop'`). As rotas são criadas como em qualquer servidor (`CreateRoute`; veja o [ConsoleApplication](../ConsoleApplication)) e `Active := True` o liga.
2. O cliente usa o motor `InProc` (`EngineType := 'InProc'`) e o endereço `inproc://shop`.
3. Chame e confira, como num teste: `Get('products', ...)` deve voltar 200 com a lista; um caminho sem rota, 404; um método que a rota não aceita (`Delete`), 405. O programa sai com código 1 se alguma conferência falhar.

## Como rodar

Pacotes: `PascalRAL` e `InProcRAL` (`inprocral` no Lazarus). Compile e execute; não abre porta.

## O que aparece na tela

```
ok    GET products: 200
ok    the list came
ok    GET nothing: 404
ok    DELETE products: 405
```

## Depois

Guia: [Testes em memória](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/testes-em-memoria). Os exemplos de plugins usam este mesmo motor para a sonda, por exemplo o [PathTraversalExample](../PathTraversalExample).
