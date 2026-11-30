# RouteGroupExample

Grupos de rotas e versões da API. Um grupo dá um prefixo e um evento a várias rotas de uma vez (aqui, uma guarda que exige um cabeçalho); as versões deixam o mesmo caminho em duas rotas, uma por versão da API. Use para separar a área administrativa do resto ou para evoluir uma API sem quebrar quem usa a antiga. Os padrões de caminho (tipo, opcional, curinga) estão no [RoutingExample](../RoutingExample); o básico de um servidor, no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **O grupo:** `Server.RouteGroups.AddGroup('admin', '/admin')` cria o grupo `admin` com o prefixo `/admin`; `OnBeforeExecute` roda antes de toda rota do grupo, e um status 400 ou maior ali encerra o pedido (a guarda responde 403 sem o cabeçalho `X-Chave: segredo`). `Description` é o texto da etiqueta do grupo no Swagger.
2. **A rota no grupo:** `CreateRoute('relatorio', ...).InGroup('admin')` entra no grupo pelo nome e vira `/admin/relatorio`.
3. **As versões:** `ApiVersioning.Enabled := True` liga o controle; a versão vem do caminho (`/v1/clientes`, `/v2/clientes`) e cada rota diz a sua com `Versions`. `Default` é a versão de quem não diz nenhuma, e `Deprecated` marca a antiga: as respostas dela levam o cabeçalho `Deprecation: true`.

## Como rodar

Pacotes: `PascalRAL`, `IndyRAL` (Delphi) ou `PascalRAL`, `fphttpral` (Lazarus). Compile e execute; o servidor escuta na porta 8000 e termina com Enter.

```
curl -i http://localhost:8000/admin/relatorio
curl -i -H "X-Chave: segredo" http://localhost:8000/admin/relatorio
curl -i http://localhost:8000/v1/clientes
curl -i http://localhost:8000/v2/clientes
curl -i http://localhost:8000/clientes
```

No Windows (PowerShell) use `curl.exe` no lugar de `curl`.

## O que aparece na tela

No programa:

```
http://localhost:8000/admin/relatorio  (header X-Chave: segredo)
http://localhost:8000/v1/clientes  and  /v2/clientes
Enter to stop...
```

Nas chamadas (saída do Lazarus no Linux, só as linhas que importam):

```
/admin/relatorio              -> 403 chave errada
/admin/relatorio + X-Chave    -> 200 rota /admin/relatorio   (Deprecation: true)
/v1/clientes                  -> 200 [{"nome":"Ana"}]        (Deprecation: true)
/v2/clientes                  -> 200 {"itens":[{"nome":"Ana"}],"total":1}
/clientes                     -> 200 [{"nome":"Ana"}]        (a versão padrão, a 1)
```

O `Deprecation: true` também aparece na `/admin/relatorio` porque ela é atendida pela versão padrão, a 1, que o exemplo marcou como obsoleta.

## Depois

Guia: [Rotas avançadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas). Para os padrões de caminho, o [RoutingExample](../RoutingExample).
