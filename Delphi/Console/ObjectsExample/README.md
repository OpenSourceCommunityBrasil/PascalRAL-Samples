# ObjectsExample

Objetos no corpo: a rota recebe um objeto já lido do JSON (ou de um formulário) e validado, e responde um objeto no formato pedido no `Accept` (JSON, YAML ou CSV). Use quando você prefere trabalhar com uma classe a montar e ler JSON na mão. O cliente deste servidor é o [ObjectClientExample](../ObjectClientExample); o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Nomes:** `RALObjectSettings.JSON.Naming := onCamel` escreve as propriedades publicadas em minúsculas com a inicial das outras palavras maiúscula (`cliente`, `email`, `itens`).
2. **A rota de objeto:** `CreateObjectRoute('pedidos', 'TPedido', ...)` lê o corpo num `TPedido` (um `TRALObject`, para o RAL chamar o `Create` virtual que cria os itens; a classe foi registrada com `RALRegisterObjectClass`) e só então chama o seu tratador, que devolve o objeto com `RALAnswerObject`.
3. **A validação:** `ValidationRules.AddRule` impõe cliente obrigatório com até 40 letras, e-mail válido e ao menos um item. Regra quebrada responde 422 em `problem+json` (o formato de erro em JSON da RFC 9457) com os erros por campo, antes do seu tratador; JSON quebrado responde 400.
4. **O formato:** `GET /itens` responde `RALAnswerObject` e o RAL escolhe JSON (padrão), YAML ou CSV pelo `Accept`.

## Como rodar

Pacotes: `PascalRAL`, `IndyRAL`, `RALModuleObjectsPackage` (Delphi) ou `PascalRAL`, `fphttpral`, `RALModuleObjectsPackage` (Lazarus). Compile e execute; o servidor escuta na porta 8000 e termina com Enter.

```
curl -d '{"cliente":"Ana","email":"ana@x.com","itens":[{"produto":"Cafe","qtd":2,"preco":12.5}]}' -H "Content-Type: application/json" http://localhost:8000/pedidos
curl -d '{"cliente":""}' -H "Content-Type: application/json" http://localhost:8000/pedidos
curl -H "Accept: text/csv" http://localhost:8000/itens
curl -H "Accept: application/yaml" http://localhost:8000/itens
```

No PowerShell use `curl.exe` e escape as aspas duplas do JSON (`'{\"cliente\":\"Ana\"}'`), ou use o `cmd`.

## O que aparece na tela

No programa:

```
POST /pedidos, GET /itens on port 8000 (curl commands in the README)
Enter to stop...
```

Nas chamadas (saída do Lazarus no Linux):

```
{"id":1,"cliente":"Ana","email":"ana@x.com","itens":[{"produto":"Cafe","qtd":2,"preco":12.5}]}   [201]
{"type":"about:blank","title":"One or more fields are invalid","status":422,"errors":{"cliente":["is required"],"itens":["o pedido precisa de itens"]}}   [422]
produto,qtd,preco
Cafe,2,12.5
- produto: Cafe
  qtd: 2
  preco: 12.5
```

## Depois

Guias: [Objetos no corpo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) e [Validação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/validacao). O cliente, no [ObjectClientExample](../ObjectClientExample); o esquema destas rotas no Swagger, no [ApiExportExample](../ApiExportExample).
