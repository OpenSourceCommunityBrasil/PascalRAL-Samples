# ConsoleApplication

O básico de um servidor com o PascalRAL: um **motor** (a unidade que de fato abre a porta e fala HTTP), uma **rota** (um caminho, como `/teste`) e um **handler** (o procedimento que responde a esse caminho). Os outros exemplos partem daqui e mostram só o recurso deles; se você está começando, comece por este.

## Passo a passo

1. Escolha o motor: é a unidade que você coloca na cláusula `uses` (`RALIndyServer` no Delphi, `RALfpHTTPServer` no Lazarus). Trocar de motor é trocar essa unidade e a classe do passo seguinte; o resto do programa não muda.
2. Crie o servidor desse motor (`TRALIndyServer.Create` ou `TRALfpHttpServer.Create`). Guarde-o num campo do tipo `TRALServer`, a classe base de todos os motores.
3. `CreateRoute('teste', Teste)` liga o caminho `/teste` ao handler `Teste`. A rota `ping` faz o mesmo com outro handler.
4. O handler recebe o pedido (`ARequest`) e preenche a resposta (`AResponse.Answer(HTTP_OK, texto, tipo)`). `HTTP_OK` é o código 200; `rctTEXTPLAIN` é o tipo `text/plain`. Tudo o que o cliente mandou (cabeçalhos, query, corpo) está em `ARequest.Params`.
5. `Start` abre a porta (8000, se você não mudar `Port`). `Stop` fecha.

## Como rodar

Pacotes: `PascalRAL` e o do motor (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Compile e execute; ENTER encerra. Com o programa rodando, em outro terminal (no Windows, use o `curl.exe` do próprio sistema ou abra o endereço no navegador):

```
curl localhost:8000/teste
curl "localhost:8000/ping?name=ana"
curl -i localhost:8000/nada
```

## O que aparece na tela

No terminal do programa:

```
server running on port 8000
press ENTER to end application...
```

No terminal do `curl` (a versão do `curl` e o nome do motor mudam de máquina para máquina):

```
RALTeste
fpHttp, ana, */*, localhost:8000, curl/8.5.0
```

A primeira resposta é o texto fixo do handler `Teste`. A segunda é a lista de tudo o que chegou (`Params.AsString`): o nome do motor (`fpHttp`), o parâmetro da query (`ana`) e os cabeçalhos `Accept`, `Host` e `User-Agent`. O terceiro pedido, para um caminho sem rota, volta com o código 404.

## Depois

Guias: [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas) e [qual motor usar](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Exemplos seguintes: [URIParams](../URIParams) (partes do caminho como parâmetros), [WebExample](../WebExample) (um site) e [InProcTestExample](../InProcTestExample) (testar o servidor sem abrir porta).
