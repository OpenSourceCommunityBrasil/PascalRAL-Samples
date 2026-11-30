# URIParams

Rotas que recebem partes do caminho como parâmetros: `/uri/1/2/3` chega ao handler com `1`, `2` e `3` como params (os valores que o RAL entrega em `ARequest.Params`). Use quando o identificador faz parte do endereço (`/clientes/42`), e não da query (`?id=42`).

## Passo a passo

1. `CreateRoute('/uri', ...)` com `AllowURIParams := True` aceita qualquer quantidade de partes depois da rota.
2. `CreateRoute('/uri/:id1/:id2/:id3', ...)` aceita só as partes nomeadas (`:id1`, `:id2` e `:id3`), na quantidade certa. Dentro do handler, `ARequest.ParamByName('id1')` dá o valor da primeira.

O servidor em si é o do [ConsoleApplication](../ConsoleApplication) (motor Indy no Delphi, `fpHTTP` no Lazarus). Os dois handlers respondem `Params.AsString`, para ver o que chegou.

## Como rodar

Pacotes: `PascalRAL` e o do motor (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Compile, execute e, com o programa rodando, peça ao servidor (porta 8000) de outro terminal (no Windows, use o `curl.exe` do sistema ou o navegador):

```
curl localhost:8000/uri/a/b
curl localhost:8000/uri/1/2/3
```

## O que aparece na tela

No terminal do programa, ao subir (ENTER encerra o servidor):

```
server running on port: 8000
press ENTER to end application...
```

No terminal do `curl`, as respostas (a versão do `curl` e o nome do motor mudam de máquina para máquina):

```
fpHttp, */*, localhost:8000, curl/8.5.0, a, b
fpHttp, */*, localhost:8000, curl/8.5.0, 1, 2, 3
```

Cada resposta é a lista de todos os parâmetros da requisição (`Params.AsString`), separados por vírgula. Os quatro primeiros não são do caminho: são o nome do motor (`fpHttp`) e os cabeçalhos `Accept` (`*/*`), `Host` (`localhost:8000`) e `User-Agent` (`curl/8.5.0`) que o RAL guarda junto. As partes do caminho (`a, b` ou `1, 2, 3`) vêm no fim.

## Depois

Guia: [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas). Rotas com tipos, parâmetro opcional e curinga: [RoutingExample](../RoutingExample).
