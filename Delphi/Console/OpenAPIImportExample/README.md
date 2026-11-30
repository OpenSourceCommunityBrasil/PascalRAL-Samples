# OpenAPIImportExample

Gera uma unit Pascal (uma classe por esquema e um cliente tipado, um método por operação) a partir de um documento OpenAPI 3.0/3.1 em JSON (OpenAPI é o formato padrão de contrato de APIs REST: lista rotas, parâmetros e tipos). Use quando a API que você vai chamar já tem contrato: em vez de escrever as classes e as rotas à mão, você importa e ganha o código. É o que a ferramenta `tools/ralopenapi` faz pela linha de comando; ela fica no repositório do PascalRAL, na pasta `tools/ralopenapi` (um `.dpr` que você compila uma vez).

## Passo a passo

1. Lê o `openapi.json` guardado na pasta (a loja de bichos de exemplo, com `allOf` (um esquema que junta outros), enum, lista de objetos e um nome que o Pascal não escreve como identificador, `type`, que é uma palavra reservada da linguagem).
2. `RALOpenAPIToPascal(texto, RALOpenAPIOptions('PetStore'))`: devolve a unit; o nome é o do arquivo que ela vai ter.
3. Grava `PetStore.pas`. Para usar: coloque a unit no projeto, com `PascalRAL` e `RALModuleObjectsPackage`. O `PetStore.pas` desta pasta é a saída guardada da última execução (ele já está no projeto, e compila).
4. Prova de que a unit gerada serve: o programa cria um `TPet` gerado e escreve o JSON dele.

## Como rodar

Rode a partir da pasta do exemplo (ele lê `openapi.json` e grava `PetStore.pas` ali). Pacotes: `PascalRAL` e `RALModuleObjectsPackage`. Compile e execute.

## O que aparece na tela

```
PetStore.pas: 210 lines
{"name":"Rex","tag":"","status":"","category":{"id":0,"name":"dog"},"photoUrls":[],"born":null,"weight":0,"vaccinated":false,"extra":"","type":"","id":7,"tags":[]}
```

O número de linhas é por volta de 210 e muda se o gerador mudar.

## Depois

Guia: [Objetos no corpo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) (seção "Importar OpenAPI"). O cliente gerado é um `TRALObjectClient`: veja o [ObjectClientExample](../ObjectClientExample).
