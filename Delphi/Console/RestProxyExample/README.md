# RestProxyExample (so Delphi)

`TRALRestProxy` e o cliente por interface: voce descreve a API numa interface com os
atributos `[GET('/produtos/{id}')]`, `[POST]`... e `TRALRestProxy.Make<I>(Client)` entrega
um objeto que faz a chamada, le a resposta e devolve o objeto. Use para consumir uma API
sem montar pedidos na mao (estilo Refit/MARS). Usa `TVirtualInterface`, entao e so Delphi.
E o cliente do `ControllersExample`: **rode o `ControllersExample` antes**.

## Passo a passo

1. A interface `IProdutos` (`IInvokable`, com GUID): um verbo e uma rota em cada metodo;
   `{id}` e preenchido pelo parametro de mesmo nome, `[FromQuery('nome')]` vai para a query.
2. `TRALRestProxy.Make<IProdutos>(Client)` cria o cliente da interface.
3. Chame os metodos: `Criar`, `Obter` e `Listar` viram POST e GETs; quem recebe o objeto o
   libera.
4. Uma resposta 400 ou maior (ou nenhuma) levanta `ERALRestProxy` com `Status` e `Body`.

## Como rodar

O servidor vem de `RAL_CONTROLLERS_HOST` e `RAL_CONTROLLERS_PORT` (padrao
`127.0.0.1:8000`). Pacotes: `PascalRAL`, `IndyRAL`, `RALModuleObjectsPackage` e
`RALModuleControllersPackage`. Rode o `ControllersExample`, compile e execute.

## O que aparece na tela

```
Criar: id 1, Cafe
Obter(1): Cafe, 12.50
Listar(caf): Cafe
Obter(99): status 404
```

## Depois

Guia: [Controllers por atributos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers)
(secao "O cliente por interface"). O servidor: `ControllersExample`. O cliente por objetos:
`ObjectClientExample`.
