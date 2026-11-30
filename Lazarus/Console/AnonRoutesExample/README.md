# AnonRoutesExample

Rotas **anônimas**: em vez de escrever um método da classe para cada rota, você escreve o handler (o procedimento que responde ao caminho) ali mesmo, onde declara a rota, com `Server.Get('/ping', procedure ... end)`. É açúcar sobre o `CreateRoute`: serve para servidores pequenos, scripts e testes; para aplicações grandes com componentes no formulário, os handlers de objeto continuam sendo o caminho.

**Onde funciona:** a unit `RALRoutesAnon` só existe onde o compilador tem métodos anônimos (`RALHasAnonMethods`): Delphi 2010 em diante e FPC 3.3 em diante. No **FPC 3.2** a unit compila vazia e este exemplo apenas avisa que o compilador não suporta (use o `CreateRoute` de sempre, como no [ConsoleApplication](../ConsoleApplication)). O fonte usa `{$IFDEF RALHasAnonMethods}` para isso.

## Passo a passo

1. `FServer.Get('/ping', procedure(ARequest: TRALRequest; AResponse: TRALResponse) begin ... end)` cria a rota `GET /ping` com o handler escrito ali. Existem `Get`, `Post`, `Put`, `Patch` e `Delete`.
2. O handler enxerga o que está em volta dele (aqui, o servidor), como qualquer método anônimo.
3. `Map('/echo', [amPOST, amPUT], procedure ... end)` aceita a lista de métodos; todas as chamadas devolvem a rota, então dá para encadear (`.Description.Text := ...`).
4. Um caminho que tem rota, mas não para aquele método, responde 405; um caminho sem rota, 404.

## Como rodar

Pacotes: `PascalRAL` e `InProcRAL` (o motor que atende dentro do próprio processo: nenhuma porta é aberta). Compile e execute. No Lazarus, precisa do FPC 3.3 ou mais novo para ver as rotas; no FPC 3.2 aparece só o aviso.

## O que aparece na tela

Com Delphi ou FPC 3.3:

```
GET /ping -> 200 pong
GET /hello -> 200 hello, anon
GET /echo -> 405
GET /nothing -> 404
```

Com FPC 3.2:

```
This compiler has no anonymous methods (FPC 3.2): use CreateRoute.
```

## Depois

Guia: [Rotas avançadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas). Exemplos vizinhos: [ConsoleApplication](../ConsoleApplication) (o servidor básico) e [RoutingExample](../RoutingExample) (parâmetros do caminho).
