# RestProxyExample (só Delphi)

`TRALRestProxy` é o cliente por interface: você descreve a API numa interface com os atributos `[GET('/produtos/{id}')]`, `[POST]`... e `TRALRestProxy.Make<I>(Client)` entrega um objeto que faz a chamada, lê a resposta e devolve o objeto. Use para consumir uma API sem montar pedidos na mão (estilo Refit/MARS, bibliotecas de outras linguagens que fazem o mesmo). Usa `TVirtualInterface` (um objeto que o Delphi cria em tempo de execução para implementar uma interface), então é só Delphi. É o cliente do [ControllersExample](../ControllersExample): **rode o [ControllersExample](../ControllersExample) antes**.

## Passo a passo

1. A interface `IProdutos` (`IInvokable`, com GUID): um verbo e uma rota em cada método; `{id}` é preenchido pelo parâmetro de mesmo nome, `[FromQuery('nome')]` vai para a query.
2. `TRALRestProxy.Make<IProdutos>(Client)` cria o cliente da interface.
3. Chame os métodos: `Criar`, `Obter` e `Listar` viram POST e GETs. Os objetos que os métodos devolvem (e os itens da lista) são **seus**: quem chamou o método é o dono e deve liberá-los com `Free`, como o programa faz; o proxy não guarda referência a eles.
4. Uma resposta 400 ou maior, ou nenhuma resposta (o servidor fora do ar, por exemplo), levanta `ERALRestProxy` com `Status` e `Body`.

## Como rodar

O servidor vem de `RAL_CONTROLLERS_HOST` e `RAL_CONTROLLERS_PORT` (padrão `127.0.0.1:8000`). Pacotes: `PascalRAL`, `IndyRAL`, `RALModuleObjectsPackage` e `RALModuleControllersPackage`. Rode o [ControllersExample](../ControllersExample), compile e execute.

## O que aparece na tela

```
Criar: id 1, Cafe
Obter(1): Cafe, 12.50
Listar(caf): Cafe
Obter(99): status 404
```

## Depois

Guia: [Controllers por atributos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers) (seção "O cliente por interface"). O servidor: [ControllersExample](../ControllersExample). O cliente por objetos: [ObjectClientExample](../ObjectClientExample).
