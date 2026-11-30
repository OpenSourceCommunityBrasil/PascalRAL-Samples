# URIParams

Rotas que recebem partes do caminho como parâmetros: `/uri/1/2/3` chega ao handler com `1`, `2` e `3` como params. Porte para Lazarus do `Delphi/Console/URIParams`. Use quando o identificador faz parte do endereço, e não da query.

## Passo a passo

1. `CreateRoute('/uri', ...)` com `AllowURIParams := True` aceita qualquer quantidade de partes depois da rota.
2. `CreateRoute('/uri/:id1/:id2/:id3', ...)` aceita só as partes nomeadas, na quantidade certa.

O servidor em si é o do [ConsoleApplication](../ConsoleApplication) (motor `fpHTTP`). Os dois handlers respondem `Params.AsString`, para ver o que chegou.

## Como rodar

Pacotes: `PascalRAL` e `fphttpral`. Compile, execute e, com o programa rodando, peça ao servidor (porta 8000) de outro terminal:

```
curl localhost:8000/uri/a/b
curl localhost:8000/uri/1/2/3
```

## O que aparece na tela

No terminal do programa, ao subir, aparecem duas linhas (ENTER encerra o servidor):

```
server running on port: 8000
press ENTER to end application...
```

No terminal do `curl`, as respostas (a versão do `curl` na sua máquina pode ser outra):

```
fpHttp, */*, localhost:8000, curl/8.5.0, a, b
fpHttp, */*, localhost:8000, curl/8.5.0, 1, 2, 3
```

Cada resposta é a lista de todos os parâmetros da requisição (`Params.AsString`), separados por vírgula. Os quatro primeiros não são do caminho: são o nome do motor (`fpHttp`) e os cabeçalhos `Accept` (`*/*`), `Host` (`localhost:8000`) e `User-Agent` (`curl/8.5.0`) que o RAL guarda junto. As partes do caminho (`a, b` ou `1, 2, 3`) vêm no fim.

## Depois

Guia: [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas).
