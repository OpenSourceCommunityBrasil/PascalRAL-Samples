# GraphQLDBExample

`TRALGraphQLDBBinding` (pacote `RALModuleGraphQLDBPackage`) liga as tabelas de um banco ao `TRALGraphQLModule`: para cada tabela lê o catálogo, cria um tipo GraphQL com as colunas e põe em `Query` um campo de lista (com `limit`, `offset`, `orderBy` e um filtro por coluna) e um campo por chave. Use quando quiser expor tabelas em GraphQL sem escrever SDL nem resolvers. O SQL sempre usa parâmetros e os nomes são conferidos no catálogo.

## Passo a passo

1. O endpoint: `GraphQL.Server := Server` (o servidor mínimo está no [ConsoleApplication](../ConsoleApplication)). Não há SDL nem resolver nosso.
2. O vínculo: `Binding.DBModule` é o banco (o mesmo módulo do DBWare), `Binding.Tables.Add('clients=Client')` diz `tabela=Tipo`, `MaxRows` limita as listas e `Binding.Module := GraphQL` entrega os tipos ao endpoint.

O programa cria o SQLite `clients.db` ao lado do executável na primeira vez, com a tabela `clients` (`id`, `name`, `city`, `credit`).

## Como rodar

Pacotes: `PascalRAL`, `RALModuleGraphQLPackage`, `RALModuleGraphQLDBPackage`, `RALDBPackage`, o do acesso (`RALDBFireDACPackage` no Delphi, `raldbsqldbpackage` no Lazarus) e o motor (`IndyRAL` / `fpHTTPRAL`). Compile, execute e, de outro terminal (os `curl` abaixo são de bash; no Windows ponha cada JSON num arquivo, por exemplo `q1.json`, e use `curl -s localhost:8000/graphql -H "Content-Type: application/json" -d @q1.json`):

```
curl -s localhost:8000/graphql -H "Content-Type: application/json" -d '{"query":"{ clients(city:\"Recife\", orderBy:\"name desc\") { id name credit } }"}'
curl -s localhost:8000/graphql -H "Content-Type: application/json" -d '{"query":"{ client(id: 2) { name city } }"}'
curl -s localhost:8000/graphql -H "Content-Type: application/json" -d '{"query":"{ clients(limit:2, offset:1, orderBy:\"credit desc\") { id name } }"}'
```

ENTER encerra o servidor.

## O que aparece na tela

No programa:

```
GraphQL on http://127.0.0.1:8000/graphql  (database clients.db)
Press ENTER to finish
```

Nos `curl`, na ordem:

```
{"data":{"clients":[{"id":"3","name":"Carla","credit":980},{"id":"1","name":"Ana","credit":1500}]}}
{"data":{"client":{"name":"Bruno","city":"Curitiba"}}}
{"data":{"clients":[{"id":"3","name":"Carla"},{"id":"2","name":"Bruno"}]}}
```

Um `orderBy` que não seja uma coluna da tabela com `asc` ou `desc` é recusado (`orderBy must be a column of "clients", with asc or desc.`), então o texto nunca vira SQL.

## Depois

Guia: [GraphQL](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/graphql), seção "Tabelas do banco como tipos". Para o endpoint com SDL e resolvers próprios, veja o [GraphQLExample](../GraphQLExample); para as mesmas tabelas em REST, o [DataAPIExample](../DataAPIExample).
