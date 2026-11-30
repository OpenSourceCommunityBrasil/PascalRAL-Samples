# DataAPIExample

Uma **data API** é REST pronto sobre tabelas: o cliente lista, lê, insere, troca, altera e apaga registros por HTTP sem você escrever rota nem `SELECT`. O `TRALDBCrudModule` (pacote `RALDBPackage` mais o do seu acesso a dados) gera todo o SQL com parâmetros e confere cada nome da URL contra o catálogo do banco. Use quando uma tabela deve virar uma API com filtros, ordenação, paginação e controle de concorrência. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

O programa cria, ao lado do executável, o banco SQLite `produtos.db` (se ainda não existir) com a tabela `produtos` (`id`, `nome`, `preco`, `estoque`, `versao`) e sobe o servidor na porta 8000.

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O módulo DBWare guarda a conexão (driver, arquivo, pool); é ele que a data API usa. O SQL dos recursos é sempre gerado pelo módulo; o `AllowAnySQL` (padrão `False`) só vale para SQL escrito pelo cliente, que este exemplo nem aceita.
2. O `TRALDBCrudModule` trabalha sobre esse módulo (`DBModule`); `TotalCount` faz as listas responderem `X-Total-Count`.
3. Um recurso é uma rota sobre uma tabela. `/produtos` aceita todos os verbos; `versao` é o `VersionField`: cresce a cada escrita e vira o ETag.
4. `ReadColumns` é o equivalente em código do verbo "Ler colunas" da IDE: preenche `Fields` a partir do catálogo.
5. Outro recurso sobre a mesma tabela: `/baratos`, só leitura (`Operations`), só produtos com `preco < 10` (`BaseFilter`) e só algumas colunas (`Fields`).
6. O `TRALSwaggerModule` publica a Swagger UI e o `swagger.json`, com o esquema de cada recurso lido do catálogo.
7. `FCrud.Server` liga o módulo ao servidor.

## Como rodar

Pacotes: `PascalRAL`, `raldbpackage`, `raldbsqldbpackage`, `RALModuleSwaggerPackage` e `fpHTTPRAL`. Compile e execute `ralDataAPIExample.lpi`. No Linux o programa usa `/usr/lib/x86_64-linux-gnu/libsqlite3.so.0` (ajuste o `LibLocation` no fonte se a sua for outra); no Windows, coloque `sqlite3.dll` ao lado do executável. ENTER encerra o servidor. Teste de outro terminal com os `curl` abaixo (no Windows, use o `curl.exe` do sistema).

## O que aparece na tela

No terminal do programa:

```
Columns read of /produtos (5):
  id
  nome
  preco
  estoque
  versao
RALServer running on Port 8000, database .../produtos.db

  http://127.0.0.1:8000/produtos
  http://127.0.0.1:8000/produtos/1
  http://127.0.0.1:8000/produtos?preco_gt=10&_sort=-preco
  http://127.0.0.1:8000/produtos?nome_cont=a&_fields=id,nome&_limit=3
  http://127.0.0.1:8000/produtos?rql=and(gt(preco,10),lt(estoque,100))
  http://127.0.0.1:8000/baratos
  http://127.0.0.1:8000/swagger/   (Swagger UI)

See the README.md for curl examples of every verb.
Press ENTER to finish
```

No terminal do `curl`, `curl http://127.0.0.1:8000/baratos` responde:

```
[{"id":1,"nome":"Caneta","preco":2.5},{"id":3,"nome":"Borracha","preco":1.2},{"id":5,"nome":"Lapis","preco":0.9}]
```

## Chamadas de exemplo

Listar, ler um registro, inserir, trocar, alterar e apagar:

```
curl http://127.0.0.1:8000/produtos
curl -i http://127.0.0.1:8000/produtos/1
curl -i -X POST http://127.0.0.1:8000/produtos -H "Content-Type: application/json" -d '{"nome":"Regua","preco":3.5,"estoque":30}'
curl -X PUT http://127.0.0.1:8000/produtos/7 -H "Content-Type: application/json" -d '{"nome":"Regua 30cm"}'
curl -X PATCH http://127.0.0.1:8000/produtos/7 -H "Content-Type: application/json" -d '{"preco":4.2}'
curl -i -X DELETE http://127.0.0.1:8000/produtos/7
```

O `POST` responde 201, com `Location: /produtos/7` e o registro. O `PUT` troca o registro todo (o que o corpo não traz vira nulo); o `PATCH` altera só o que o corpo traz. O `DELETE` responde 204, e 404 se o registro não existe.

Filtros da sintaxe simples:

```
curl "http://127.0.0.1:8000/produtos?preco_gt=10&_sort=-preco"
curl "http://127.0.0.1:8000/produtos?nome_cont=a&_fields=id,nome&_limit=3"
curl "http://127.0.0.1:8000/produtos?id_in=1,2,3"
curl "http://127.0.0.1:8000/produtos?_page=2&_per_page=2"
curl -i "http://127.0.0.1:8000/produtos?estoque_lt=100"
```

A última mostra o cabeçalho `X-Total-Count` (`TotalCount` está ligado). Todos os sufixos: `_gt`, `_gte`, `_lt`, `_lte`, `_ne`, `_like`, `_cont`, `_sw`, `_ew`, `_in`, `_nin`, `_null`.

RQL (o filtro todo no parâmetro `rql`):

```
curl "http://127.0.0.1:8000/produtos?rql=and(gt(preco,10),lt(estoque,100))"
curl "http://127.0.0.1:8000/produtos?rql=or(eq(nome,Caneta),starts(nome,Ca))&filter-syntax=rql"
curl "http://127.0.0.1:8000/produtos?rql=sort(-preco),limit(3)"
```

ETag e `If-Match` (concorrência otimista; `versao` cresce a cada escrita):

```
curl -i http://127.0.0.1:8000/produtos/1                    # ETag: "1"
curl -i -X PATCH http://127.0.0.1:8000/produtos/1 -H "If-Match: \"1\"" -H "Content-Type: application/json" -d '{"preco":2.75}'   # 200, ETag: "2"
curl -i -X PATCH http://127.0.0.1:8000/produtos/1 -H "If-Match: \"1\"" -H "Content-Type: application/json" -d '{"preco":2.99}'   # 412: a versao agora e 2
```

O recurso só de leitura e os erros:

```
curl http://127.0.0.1:8000/baratos
curl -i -X DELETE http://127.0.0.1:8000/baratos/1           # 405
curl -i "http://127.0.0.1:8000/produtos?senha=1"            # 400: coluna desconhecida
```

## Depois

Guias: [Recursos REST sobre tabelas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware-recursos) e [Swagger](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/swagger).
