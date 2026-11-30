# OpenAPIImportExample

Gera uma unit Pascal (uma classe por esquema e um cliente tipado, um metodo por operacao)
a partir de um documento OpenAPI 3.0/3.1 em JSON. Use quando a API que voce vai chamar ja
tem contrato: em vez de escrever as classes e as rotas a mao, voce importa e ganha o codigo.
E o que a ferramenta `tools/ralopenapi` faz pela linha de comando.

## Passo a passo

1. Le o `openapi.json` guardado na pasta (a loja de bichos de exemplo, com `allOf`, enum,
   lista de objetos e um nome que o Pascal nao escreve, `type`).
2. `RALOpenAPIToPascal(texto, RALOpenAPIOptions('PetStore'))`: devolve a unit; o nome e o do
   arquivo que ela vai ter.
3. Grava `PetStore.pas`. Para usar: coloque a unit no projeto, com `PascalRAL` e
   `RALModuleObjectsPackage`. O `PetStore.pas` desta pasta e a saida guardada da ultima
   execucao (ele ja esta no projeto, e compila).
4. Prova de que a unit gerada serve: o programa cria um `TPet` gerado e escreve o JSON dele.

## Como rodar

Rode a partir da pasta do exemplo (ele le `openapi.json` e grava `PetStore.pas` ali).
Pacotes: `PascalRAL` e `RALModuleObjectsPackage`. Compile e execute.

## O que aparece na tela

```
PetStore.pas: 210 lines
{"name":"Rex","tag":"","status":"","category":{"id":0,"name":"dog"},"photoUrls":[],"born":null,"weight":0,"vaccinated":false,"extra":"","type":"","id":7,"tags":[]}
```

## Depois

Guia: [Objetos no corpo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos)
(secao "Importar OpenAPI"). O cliente gerado e um `TRALObjectClient`: veja o
`ObjectClientExample`.
