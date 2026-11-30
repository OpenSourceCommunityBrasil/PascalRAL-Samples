# ControllersExample (Delphi 2010 e posteriores)

Um CRUD de produtos escrito como controller: as rotas saem dos métodos de uma classe, marcados com atributos (`[GET]`, `[POST]`...). O módulo cria as rotas, preenche os parâmetros (caminho, query, corpo) e escreve o que o método devolve. Use quando você prefere declarar a API como uma classe a registrar rota por rota. O [RestProxyExample](../RestProxyExample) é o cliente deste servidor; o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

No Lazarus/FPC 3.2 não há atributos (nem o módulo de controllers): não existe versão para o Lazarus; o [ObjectsExample](../ObjectsExample) faz o mesmo com rotas.

## Passo a passo

1. **A classe:** `[Path('/produtos')]` dá o caminho base e cada método diz o verbo e o caminho: `[GET]`, `[GET('/{id}')]`, `[POST]`, `[DELETE('/{id}')]`.
2. **Query:** `[FromQuery('nome')]` lê o parâmetro `nome` da query; o `TObjectList` que o método devolve vira JSON e é liberado pelo RAL depois da resposta.
3. **Caminho:** `{id}` chega no parâmetro de mesmo nome.
4. **Corpo:** um parâmetro objeto (`AProduto: TProduto`) é o corpo, lido e validado antes da chamada. `TProduto` tem `[Required]`, `[MaxLength]` e `[Range]` nas propriedades: regra quebrada é 422.
5. **Exceção vira status:** `ExceptionMap.AddMapping('ENotFound', 404)` faz o produto inexistente responder 404.
6. **O módulo:** `TRALControllerModule` cria as rotas do controller (`RegisterController`) e se liga ao servidor.

## Como rodar

Pacotes: `PascalRAL`, `IndyRAL`, `RALModuleObjectsPackage` e `RALModuleControllersPackage`. Compile e execute; o servidor escuta na porta 8000 e termina com Enter.

```
curl -d '{"Nome":"Cafe","Preco":12.5}' -H "Content-Type: application/json" http://localhost:8000/produtos
curl "http://localhost:8000/produtos?nome=caf"
curl http://localhost:8000/produtos/1
curl -X DELETE http://localhost:8000/produtos/1
```

No PowerShell use `curl.exe` e escape as aspas duplas do JSON (`'{\"Nome\":\"Cafe\",\"Preco\":12.5}'`).

## O que aparece na tela

No programa:

```
/produtos on port 8000 (curl commands in the README)
Enter to stop...
```

Nas chamadas (Delphi 13, Windows):

```
POST   /produtos           -> 201 {"Id":1,"Nome":"Cafe","Preco":12.5}
POST   /produtos (inválido) -> 422
GET    /produtos?nome=caf  -> 200 [{"Id":1,"Nome":"Cafe","Preco":12.5}]
GET    /produtos/1         -> 200 {"Id":1,"Nome":"Cafe","Preco":12.5}
GET    /produtos/9         -> 404
DELETE /produtos/1         -> 204
GET    /produtos           -> 200 []
```

## Depois

Guia: [Controllers por atributos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers). O cliente, no [RestProxyExample](../RestProxyExample); sem atributos, o [ObjectsExample](../ObjectsExample).
