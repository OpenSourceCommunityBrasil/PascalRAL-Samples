# StatefulExample

Um **recurso com estado** é um objeto que vive entre uma chamada e outra: as rotas são métodos dele e o que ele guarda em campos comuns (aqui, o carrinho de compras) continua lá na próxima chamada. Use quando cada usuário precisa do seu próprio objeto no servidor. O `TRALStatefulModule` dá um objeto por **sessão**, identificada por um cookie (`ralres`). O servidor roda sobre o motor **InProc** (sem abrir porta); o básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O recurso é uma classe filha de `TRALStatefulResource` (`TCart`); o que ela guarda em campos é o estado (`FItems`).
2. As rotas do recurso são métodos dele, declaradas em `DefineRoutes` com `Route('cart/add', Add, '...')`.
3. `StartSession` mantém esta instância e manda o cookie de sessão ao cliente. Sem essa chamada o objeto morre junto com o pedido.
4. `RALRegisterResource(TCart)` registra a classe para o módulo achá-la pelo nome.
5. `TRALStatefulModule` com `ResourceClass := 'TCart'` e `Lifetime := mlPerSession`: uma instância de `TCart` por sessão.

O programa simula dois usuários, `ana` e `bia`, cada um guardando o cookie que o servidor mandou, como um navegador faria.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL` e `RALModuleStatefulPackage`. Compile `RALStatefulExample.dpr` (Delphi) ou `ralStatefulExample.lpi` (Lazarus) e execute; o programa termina sozinho.

## O que aparece na tela

```
ana GET /cart/add?item=pizza -> 1 item(s)
bia GET /cart/add?item=salad -> 1 item(s)
ana GET /cart/add?item=soda -> 2 item(s)
ana GET /cart -> pizza,soda
bia GET /cart -> salad
sessions alive: 2
```

Cada uma vê só o seu carrinho, e o módulo conta duas sessões vivas.

## Depois

Guia: [Recursos com estado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/recursos-com-estado). Exemplo vizinho: [ConsoleApplication](../ConsoleApplication).
