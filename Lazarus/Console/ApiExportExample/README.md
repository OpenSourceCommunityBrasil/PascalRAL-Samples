# ApiExportExample

A descrição da API gravada em arquivo: um documento OpenAPI (o formato padrão de contrato de APIs REST, usado pelo Swagger UI, por geradores de código e pelo `ralopenapi`, a ferramenta do repositório do PascalRAL, pasta `tools/ralopenapi`, que gera código Pascal a partir dele) e uma coleção do Postman (o arquivo que o aplicativo Postman importa para testar a API). É o mesmo conteúdo que o módulo Swagger serve em `/swagger`, mas sem servidor no ar: serve para versionar o contrato, publicá-lo num portal ou importá-lo no Postman. As rotas e as descrições são o contrato.

## Passo a passo

1. Um servidor (`TRALInProcServer`, que nem abre porta) com duas rotas; a descrição (terceiro parâmetro de `CreateRoute`) aparece nos documentos. Um `TRALSwaggerModule` só dá o título e a versão.
2. `TRALSwaggerExporter.ExportToFile(Server, 'openapi.json')` grava o documento OpenAPI 3.1.
3. `TRALPostmanExporter.ExportToFile(Server, 'postman.json')` grava a coleção v2.1: um pedido por rota e método, com a variável `ral_url` para o endereço.
4. O programa lê os dois arquivos de volta com `TRALJSON.ParseJSON` e conta as entradas. Se o arquivo não fosse JSON válido, levantaria exceção; o exemplo não trata essa exceção (é só uma demonstração; em código de verdade, ponha o `ParseJSON` num `try..except`).

## Como rodar

Os arquivos saem na pasta atual. Pacotes: `PascalRAL`, o motor `InProcRAL` (`inprocral` no Lazarus; um motor que não abre rede) e `RALModuleSwaggerPackage`. Compile e execute.

## O que aparece na tela

```
openapi.json: valid JSON, 384 bytes, paths has 2 entries
postman.json: valid JSON, 549 bytes, item has 2 entries
```

Os tamanhos são por volta de 384 e 549 bytes; mudam se o texto das rotas ou a versão do gerador mudarem.

## Depois

Guia: [Swagger e Postman](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/swagger). A página servida pelo próprio servidor: [ObjectsExample](../ObjectsExample) (`/swagger`). Gerar código a partir do OpenAPI: [OpenAPIImportExample](../OpenAPIImportExample).
