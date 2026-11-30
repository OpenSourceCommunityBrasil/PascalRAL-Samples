# TemplateExample

Um **template** é um texto com lacunas (`{{nome}}`) que o servidor preenche com dados para montar uma página. O PascalRAL traz o motor **Mustache** (`TRALMustacheEngine`): `{{nome}}` escapa o HTML, `{{#lista}}...{{/lista}}` repete um trecho para cada item (ou cada registro de um dataset), `{{>parcial}}` inclui outro template e `{{$bloco}}` define pedaços que um layout permite trocar. Use para páginas HTML geradas no servidor. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. Os dados são um `TRALTemplateMap`. Um dataset dentro dele (`Add('produtos', dataset)`) é percorrido por `{{#produtos}}`, um registro por vez; `{{^produtos}}` aparece quando ele está vazio.
2. `FEngine.Render(AResponse, 'produtos', [dados])` renderiza o template registrado e escreve direto na resposta.
3. `RenderSource` renderiza um texto na hora, sem template registrado nem cache. `{{nome}}` escapa o HTML (`<b>` sai `&lt;b&gt;`).
4. `AddTemplate` registra os templates pelo nome: o `layout` (com os blocos `{{$title}}` e `{{$content}}`), o parcial `linha` e a página `produtos`.
5. `Layout := 'layout'`: toda página renderizada pelo motor entra dentro do layout, como o bloco `content`; o `{{$title}}` da página substitui o do layout.
6. Os templates são registrados antes de o servidor subir.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleWebPackage` e o do motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). O dataset em memória é um `TClientDataSet` com `MidasLib` no Delphi e um `TBufDataset` no Lazarus. Compile `RALTemplateExample.dpr` ou `ralTemplateExample.lpi` e execute; ENTER encerra. Em outro terminal (no Windows, use o `curl.exe` do sistema ou o navegador):

```
curl localhost:8000/produtos
curl "localhost:8000/ola?nome=%3Cb%3EAna%3C/b%3E"
```

## O que aparece na tela

No terminal do programa:

```
RALServer running on Port 8000
Try /produtos and /ola?nome=%3Cb%3E
Press ENTER to finish
```

Na primeira chamada (o nome `Mouse <sem fio>` saiu escapado):

```
<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>Produtos - Loja do Exemplo</title></head>
<body>
<h1>Loja do Exemplo</h1>
<table border="1">
<tr><td>Teclado</td><td>Periféricos</td><td>129,90</td></tr>
<tr><td>Mouse &lt;sem fio&gt;</td><td>Periféricos</td><td>59,90</td></tr>
<tr><td>Monitor</td><td>Vídeo</td><td>899,00</td></tr>

</table></body></html>
```

Na segunda: `Olá, &lt;b&gt;Ana&lt;/b&gt;!`

## Depois

Guia: [Templates](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/templates). Vizinho: [WebExample](../WebExample) (servir arquivos de um site).
