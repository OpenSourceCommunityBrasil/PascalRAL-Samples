# RoutingExample

Padrões de rota do RAL 2.0: um parâmetro com tipo e restrição, uma parte opcional, um curinga (que pega o resto do caminho) e o método `QUERY` (uma busca com corpo, que se repete sem efeito colateral, como o `GET`). Use quando a URL precisa carregar valores e você quer que o RAL recuse o que não serve antes de chamar o seu código. Um servidor com plugins e módulos está no [ConsoleApplication](../ConsoleApplication); grupos de rotas e versões da API estão no [RouteGroupExample](../RouteGroupExample).

## Passo a passo

1. **Parâmetro tipado:** `produtos/:id<int:range(1,9999)>`. O RAL confere que o `id` é inteiro entre 1 e 9999; `/produtos/abc` e `/produtos/0` respondem 404 sem chegar ao seu código (outra rota pode atender, senão é 404).
2. **Parte opcional:** `pedidos/:status?` atende `/pedidos` e `/pedidos/abertos`; o `?` só vale no fim do caminho, e o parâmetro só existe quando o cliente o mandou (`ParamByName` devolve `nil`).
3. **Curinga:** `arquivos/*caminho` pega o resto do caminho, com barras (`/arquivos/docs/manual.txt` dá `docs/manual.txt`); só vale no último trecho.
4. **QUERY:** `.Allow([amQUERY])` aceita o método `QUERY`; um `GET` na mesma rota responde 405.

## Como rodar

Pacotes: `PascalRAL`, `IndyRAL` (Delphi) ou `PascalRAL`, `fphttpral` (Lazarus). Compile e execute; o servidor escuta na porta 8000 e termina com Enter.

```
curl http://localhost:8000/produtos/7
curl -i http://localhost:8000/produtos/abc
curl http://localhost:8000/pedidos
curl http://localhost:8000/pedidos/abertos
curl http://localhost:8000/arquivos/docs/manual.txt
curl -X QUERY -d 'cidade=Recife' http://localhost:8000/busca
```

No Windows (PowerShell) use `curl.exe` no lugar de `curl`; as aspas simples do `-d` funcionam do mesmo jeito.

## O que aparece na tela

No programa:

```
http://localhost:8000/produtos/7
http://localhost:8000/pedidos  and  /pedidos/abertos
http://localhost:8000/arquivos/docs/manual.txt
curl -X QUERY -d 'cidade=Recife' http://localhost:8000/busca
Enter to stop...
```

Nas chamadas (saída do Lazarus no Linux):

```
GET /produtos/7 -> rota /produtos/7 [200]
GET /produtos/abc -> 404 - Not Found
GET /produtos/0 -> 404 - Not Found
GET /pedidos -> todos os pedidos [200]
GET /pedidos/abertos -> pedidos abertos [200]
GET /arquivos/docs/manual.txt -> arquivo: docs/manual.txt [200]
QUERY /busca -> busca por: cidade=Recife [200]
GET /busca -> 405
```

## Depois

Guia: [Rotas avançadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas). Para grupos e versões, o [RouteGroupExample](../RouteGroupExample); para o servidor em si, o [ConsoleApplication](../ConsoleApplication).
