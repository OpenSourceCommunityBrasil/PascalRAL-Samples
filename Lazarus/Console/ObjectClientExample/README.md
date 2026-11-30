# ObjectClientExample

`TRALObjectClient` e o cliente tipado: voce entrega um objeto e recebe um objeto, e o RAL
faz o JSON pelo mesmo serializador que o servidor usa. Use quando a API e sua (ou tem um
contrato de classes) e voce nao quer montar nem ler JSON na mao. E o cliente do
`ObjectsExample`: **rode o `ObjectsExample` antes**.

## Passo a passo

1. Preencha um objeto (`TPedido` com um `TItem`); as classes espelham o contrato do
   servidor, e o JSON usa o nome das propriedades (`RALObjectSettings.JSON.Naming := onCamel`
   dos dois lados).
2. `Api.Post('/pedidos', Order, Created)`: envia o objeto como JSON e le a resposta 2xx no
   segundo objeto; o retorno e o status.
3. Uma regra quebrada no servidor volta como status (422), sem excecao; o texto do
   `problem+json` fica em `Api.LastText`.

## Como rodar

O servidor vem de `RAL_OBJECTS_HOST` e `RAL_OBJECTS_PORT` (padrao `127.0.0.1:8000`).
Pacotes: `PascalRAL`, `RALModuleObjectsPackage` e o motor de cliente (`IndyRAL` no Delphi,
`fphttpral` no Lazarus). Rode o `ObjectsExample`, compile e execute.

## O que aparece na tela

```
POST /pedidos: 201, id 1, 1 item(s), first: Cafe
POST without customer: 422
{"type":"about:blank","title":"One or more fields are invalid","status":422,"errors":{"cliente":["is required"]}}
```

## Depois

Guia: [Objetos no corpo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos).
O servidor: `ObjectsExample`. Descrever a API como interface: `RestProxyExample`.
