# GraphQLExample

*GraphQL* é uma forma de API com **um** endpoint em que o cliente descreve, numa consulta (*query*), exatamente os dados que quer, inclusive os aninhados, em vez de chamar várias rotas fixas. O `TRALGraphQLModule` (pacote `RALModuleGraphQLPackage`) atende esse endpoint a partir de um esquema escrito em SDL (a linguagem de esquemas do GraphQL) e de *resolvers* (métodos seus que respondem um campo). Use quando clientes diferentes precisam de recortes diferentes dos mesmos dados.

## Passo a passo

1. O esquema, em SDL: os tipos (`Book`, `Author`), o que uma `Query` pode pedir (`books`, `book`) e o que uma `Mutation` pode alterar (`addBook`). Vai em `Schema.Text`. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
2. Um resolver por campo que precisa de código: `Resolvers.AddResolver(tipo, campo, método)`. O método responde JSON (`ReturnJSON`, `ReturnValue`); um campo sem resolver lê o próprio nome no JSON do pai, por isso `Book.title` não precisa de nenhum, e só `Book.author` e `Author.books` (que mudam de forma) têm. Os resolvers rodam nas threads do servidor: num programa de verdade, proteja os dados compartilhados.
3. Os limites valem antes de a consulta rodar: `MaxDepth` é a profundidade máxima (há outros, como `MaxComplexity`).

## Como rodar

Pacotes: `PascalRAL`, `RALModuleGraphQLPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute o projeto (`RALGraphQLExample.dpr` no Delphi, `ralgraphqlexample.lpi` no Lazarus): o programa sobe na porta 8096 e espera ENTER.

Abra http://localhost:8096/graphql no navegador: o GraphiQL (carregado de uma CDN, precisa de internet) mostra o esquema em *Docs* e roda consultas. Pelo `curl`:

```
curl -X POST localhost:8096/graphql -H "Content-Type: application/json" -d '{"query":"{ books(author: \"Machado de Assis\") { title year author { name } } }"}'
curl -X POST localhost:8096/graphql -H "Content-Type: application/json" -d '{"query":"mutation { addBook(book: {title: \"Vidas Secas\", year: 1938, author: \"Graciliano Ramos\"}) { id title } }"}'
```

No Windows (`cmd`), as aspas do JSON precisam de barra: `-d "{\"query\":\"{ book(id: 1) { title } }\"}"`.

## O que aparece na tela

No console do servidor:

```
GraphQL at http://localhost:8096/graphql (GraphiQL in a browser)
Press ENTER to finish
```

As respostas do `curl`, na ordem acima:

```
{"data":{"books":[{"title":"Dom Casmurro","year":1899,"author":{"name":"Machado de Assis"}},{"title":"Memorias Postumas de Bras Cubas","year":1881,"author":{"name":"Machado de Assis"}}]}}
{"data":{"addBook":{"id":"4","title":"Vidas Secas"}}}
```

## Depois

Guia: [GraphQL](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/graphql). Tabelas de banco como tipos GraphQL: [GraphQLDBExample](../GraphQLDBExample).
