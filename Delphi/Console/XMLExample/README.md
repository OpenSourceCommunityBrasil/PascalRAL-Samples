# XMLExample

O XML do PascalRAL 2.0 (pacote `RALModuleXMLPackage`): Pascal puro, igual em todos os compiladores e plataformas, e o mesmo que o Storage XML e o SOAP (protocolo de serviços web que troca mensagens em XML) usam. O exemplo escreve um pedido, lê os itens um a um sem montar árvore e depois pergunta por caminhos. Use o leitor para documentos grandes, o writer para gerar saída sem acumular memória e o DOM (a árvore do documento inteira na memória) para documentos pequenos que você consulta.

## Passo a passo

1. **Escrever:** `TRALXMLWriter` grava num stream, elemento por elemento (`StartElement`, `Attribute`, `ElementText`, `Text`, `EndElement`); o `&` do texto sai escapado. O `True` do construtor liga a indentação: o XML sai com quebras de linha e recuos, fácil de ler.
2. **Ler (pull):** o leitor "pull" é você quem puxa o próximo pedaço. `TRALXMLReader.Read` avança de token (uma peça do documento: abre elemento, texto, fecha elemento) em token; o programa só olha os `xtkStartElement` de `item`, pega o atributo com `AttributeValue` e o texto com `ReadElementText`. Só o token atual fica na memória.
3. **DOM com caminhos:** `TRALXMLDocument.LoadFromString` monta a árvore e `GetText`, `GetAttribute` e `GetNodes` respondem a um subconjunto do XPath (uma linguagem de caminhos para achar nós num XML: `/a/b`, `a/b[2]`, `//c`, `item[@id='7']`, `a/b/@x`).

## Como rodar

Pacotes: `PascalRAL` e `RALModuleXMLPackage`. Compile e execute.

## O que aparece na tela

```
Written:
<?xml version="1.0" encoding="UTF-8"?>
<order number="42">
  <customer>Maria &amp; Sons</customer>
  <item sku="A1">9.90</item>
  <item sku="B2">19.50</item>
  <item sku="C3">4.25</item>
</order>
Pulled:
  item A1 costs 9.90
  item B2 costs 19.50
  item C3 costs 4.25
Asked by path:
  customer: Maria & Sons
  second item: 19.50
  sku C3 costs: 4.25
  order number: 42
  items: 3, first costs 9.90
```

## Depois

Guia: [XML](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/xml). Para datasets em XML, o [StorageFormatsExample](../StorageFormatsExample) e a página [Storage XML](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/storage-xml).
