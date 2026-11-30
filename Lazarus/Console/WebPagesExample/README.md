# WebPagesExample

Uma *página* do servidor é uma rota que renderiza um modelo (*template*) com dados. O `TRALViewModule` (pacote `RALModuleWebPackage`) liga rotas a modelos [Mustache](https://mustache.github.io/) do `TRALMustacheEngine`, e um evento da rota preenche os dados. Um pedido do **HTMX** (um script que troca um pedaço da página pelo HTML que o servidor devolve, sem JavaScript seu) recebe só o pedaço, sem o *layout* (a moldura comum às páginas). Use para sites e painéis renderizados no servidor.

O que antes estava junto neste exemplo agora tem pasta própria: a sessão do visitante no [WebSessionExample](../WebSessionExample), a proteção de formulários no [CSRFExample](../CSRFExample), a verificação de arquivos enviados no [UploadScanExample](../UploadScanExample) e o store de arquivos no [FileStoreExample](../FileStoreExample).

## Passo a passo

1. Os modelos: `AddTemplate` (aqui no código; `TemplateRoot` leria arquivos) para o layout, a lista (usada como parcial, `{{>list}}`) e a página; `Layout` diz em qual modelo as páginas inteiras entram.
2. As views: `CreateView(rota, modelo, evento)`. O evento recebe um `TRALViewContext` e o enche com `Add`, `AddBoolean` ou `AddOwned` (este entrega o objeto para o motor liberar depois do render). O evento roda em threads do servidor: a lista é protegida por uma seção crítica. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication).
3. Um pedido comum a `/` devolve a página inteira: layout, lista e formulário (o `hx-post` do formulário manda o campo para `/items` e troca só a lista).
4. Um pedido com o cabeçalho `HX-Request` (o que o HTMX envia) devolve só a lista, e `TRALHtmx.TriggerEvent` põe o cabeçalho `HX-Trigger` que o HTMX transforma num evento da página.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebPackage` e o motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute o projeto (`RALWebPagesExample.dpr` no Delphi, `ralWebPagesExample.lpi` no Lazarus). O programa sobe na porta 8000, faz os dois pedidos acima com um `TRALClient` e sai. Com `--serve` ele espera ENTER: abra http://localhost:8000/ no navegador (a página carrega o HTMX de uma CDN, então precisa de internet) e adicione itens à lista.

## O que aparece na tela

```
Pages at http://localhost:8000/
GET / -> 200 <!DOCTYPE html><html><head><meta charset="utf-8"><title>RAL pages</title><script src="https://unpkg.com/htmx.org@2.0.4"></script></head><body><h1>Todo list</h1><ul id="list"><li>buy milk</li></ul><form hx-post="/items" hx-target="#list" hx-swap="outerHTML"><input name="item" placeholder="new item"><button>Add</button></form></body></html>
POST /items (HTMX) -> 200 <ul id="list"><li>buy milk</li><li>walk the dog</li></ul>
   HX-Trigger: itemAdded
```

## Depois

Guia: [Páginas e HTMX](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/paginas) e [Templates (Mustache)](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/templates). Só o motor de modelos, sem servidor: [TemplateExample](../TemplateExample). O mesmo servidor com sessão de visitante: [WebSessionExample](../WebSessionExample).
