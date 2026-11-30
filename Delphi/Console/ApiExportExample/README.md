# ApiExportExample

A descricao da API gravada em arquivo: um documento OpenAPI (para o Swagger UI, geradores
de codigo, o `ralopenapi`) e uma colecao do Postman. O mesmo conteudo que o modulo Swagger
serve em `/swagger`, mas sem servidor no ar: serve para versionar o contrato, publica-lo
num portal ou importa-lo no Postman. As rotas e as descricoes sao o contrato.

## Passo a passo

1. Um servidor (`TRALInProcServer`, que nem abre porta) com duas rotas; a descricao (terceiro
   parametro de `CreateRoute`) aparece nos documentos. Um `TRALSwaggerModule` so da o titulo
   e a versao.
2. `TRALSwaggerExporter.ExportToFile(Server, 'openapi.json')` grava o documento OpenAPI 3.1.
3. `TRALPostmanExporter.ExportToFile(Server, 'postman.json')` grava a colecao v2.1: um pedido
   por rota e metodo, com a variavel `ral_url` para o endereco.
4. O programa le os dois arquivos de volta com `TRALJSON.ParseJSON` e conta as entradas:
   se nao fosse JSON valido, levantaria excecao.

## Como rodar

Os arquivos saem na pasta atual. Pacotes: `PascalRAL`, o motor `InProcRAL` (`inprocral` no
Lazarus) e `RALModuleSwaggerPackage`. Compile e execute.

## O que aparece na tela

```
openapi.json: valid JSON, 384 bytes, paths has 2 entries
postman.json: valid JSON, 546 bytes, item has 2 entries
```

## Depois

Guia: [Swagger e Postman](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/swagger).
A pagina servida pelo proprio servidor: `ObjectsExample` (`/swagger`). Gerar codigo a partir
do OpenAPI: `OpenAPIImportExample`.
