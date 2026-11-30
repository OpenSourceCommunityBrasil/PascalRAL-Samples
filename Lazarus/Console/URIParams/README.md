# URIParams

Rotas que recebem partes do caminho como parâmetros: `/uri/1/2/3` chega ao handler com `1`, `2` e `3` como params. Porte para Lazarus do `Delphi/Console/URIParams`. Use quando o identificador faz parte do endereço, e não da query.

## Passo a passo

1. `CreateRoute('/uri', ...)` com `AllowURIParams := True` aceita qualquer quantidade de partes depois da rota.
2. `CreateRoute('/uri/:id1/:id2/:id3', ...)` aceita só as partes nomeadas, na quantidade certa.

O servidor em si é o do `ConsoleApplication` (motor `fpHTTP`). Os dois handlers respondem `Params.AsString`, para ver o que chegou.

## Como rodar

Pacotes: `PascalRAL` e `fphttpral`. Compile, execute e peça ao servidor (porta 8000):

```
curl localhost:8000/uri/a/b
curl localhost:8000/uri/1/2/3
```

## O que aparece na tela

```
fpHttp, */*, localhost:8000, curl/8.5.0, a, b
fpHttp, */*, localhost:8000, curl/8.5.0, 1, 2, 3
```

Os primeiros itens são os cabeçalhos da requisição; as partes do caminho vêm no fim.

## Depois

Guia: [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas).
