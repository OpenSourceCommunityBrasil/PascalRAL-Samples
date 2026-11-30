# ObjectClientExample

`TRALObjectClient` é o cliente tipado: você entrega um objeto e recebe um objeto, e o RAL faz o JSON pelo mesmo serializador (o código que transforma objeto em JSON e de volta) que o servidor usa. Use quando a API é sua (ou tem um contrato de classes) e você não quer montar nem ler JSON na mão. É o cliente do [ObjectsExample](../ObjectsExample): **rode o [ObjectsExample](../ObjectsExample) antes**.

## Passo a passo

1. Preencha um objeto (`TPedido` com um `TItem`); as classes espelham o contrato do servidor, e o JSON usa o nome das propriedades. `RALObjectSettings.JSON.Naming := onCamel` (propriedade `Cliente` vira `cliente` no JSON) é configurado **neste programa**, para o cliente; o servidor precisa da mesma linha, e é o [ObjectsExample](../ObjectsExample) que a tem no código dele. Se os dois lados discordam do estilo dos nomes, os campos não casam.
2. `Api.Post('/pedidos', Order, Created)`: envia o objeto como JSON e lê a resposta 2xx no segundo objeto; o retorno é o status.
3. Uma regra quebrada no servidor volta como status (422), sem exceção; o texto do `problem+json` (o formato padrão de erro em JSON, RFC 9457) fica em `Api.LastText`.

## Como rodar

O servidor vem de `RAL_OBJECTS_HOST` e `RAL_OBJECTS_PORT` (padrão `127.0.0.1:8000`). Pacotes: `PascalRAL`, `RALModuleObjectsPackage` e o motor de cliente (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Rode o [ObjectsExample](../ObjectsExample), compile e execute.

## O que aparece na tela

```
POST /pedidos: 201, id 1, 1 item(s), first: Cafe
POST without customer: 422
{"type":"about:blank","title":"One or more fields are invalid","status":422,"errors":{"cliente":["is required"]}}
```

## Depois

Guia: [Objetos no corpo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos). O servidor: [ObjectsExample](../ObjectsExample). Descrever a API como interface: [RestProxyExample](../../../Delphi/Console/RestProxyExample) (só Delphi).
