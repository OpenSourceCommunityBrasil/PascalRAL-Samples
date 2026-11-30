# HypermediaExample

**Hipermídia** é responder um recurso junto com os *links* para o que se pode fazer a partir dele (o pedido do cliente, os pedidos dele...). Use quando o mesmo recurso precisa sair em formatos diferentes: JSON puro, HAL, JSON:API ou uma página HTML, conforme o cabeçalho `Accept` que o cliente manda. Aqui o servidor roda sobre o motor **InProc** (o cliente chama o servidor dentro do próprio programa, sem abrir porta); o básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. Uma rota comum, `clientes/:id`, que responde JSON puro e não sabe nada de HAL nem de HTML.
2. Descreva o recurso no `TRALHypermediaPlugin`: o caminho a que ele se aplica (`Path`), o nome do tipo (`ResourceType`) e o título (`Title`).
3. Declare os links que sairão em todos os formatos (`Links.Add('pedidos=/clientes/{id}/pedidos')`, no formato `nome=modelo`).
4. Ligue o plugin ao servidor (`FPlugin.Server := FServer`). Daqui em diante o formato da resposta segue o `Accept`.
5. O cliente pede a mesma rota quatro vezes, trocando só o `Accept`.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL`, `RALNetPackage`, `RALStoragePackage`, `RALModuleWebPackage` e `RALModuleHypermediaPackage`. Compile `RALHypermediaExample.dpr` (Delphi) ou `ralHypermediaExample.lpi` (Lazarus) e execute; o programa termina sozinho.

## O que aparece na tela

```
Accept: application/json
  application/json; charset=utf-8
  {"id":7,"nome":"Ana","cidade":"Recife"}
Accept: application/hal+json
  application/hal+json; charset=utf-8
  {"id":7,"nome":"Ana","cidade":"Recife","_links":{"self":{"href":"/clientes/7"},"pedidos":{"href":"/clientes/7/pedidos"}}}
Accept: application/vnd.api+json
  application/vnd.api+json; charset=utf-8
  {"links":{"self":"/clientes/7","pedidos":"/clientes/7/pedidos"},"data":{"type":"clientes","id":"7","attributes":{"nome":"Ana","cidade":"Recife"}}}
Accept: text/html
  text/html; charset=utf-8
  <!DOCTYPE html>
  <html><head><meta charset="utf-8"><title>Cliente</title></head><body>
  <h1>Cliente</h1>
  <dl>
  <dt>id</dt><dd>7</dd>
  <dt>nome</dt><dd>Ana</dd>
  <dt>cidade</dt><dd>Recife</dd>
  </dl>
  <nav><a rel="pedidos" href="/clientes/7/pedidos">pedidos</a> </nav>
  </body></html>
```

O mesmo handler serviu os quatro formatos: o plugin reescreve a resposta depois que ele roda.

## Depois

Guia: [HAL, JSON:API e HTML](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hipermidia). Exemplo vizinho: [InProcTestExample](../InProcTestExample) (o motor InProc).
