# MCPDBToolsExample

`TRALMCPDBTools` (pacote `RALModuleMCPDBPackage`) é a ponte entre o servidor MCP e o banco: cada ferramenta executa **uma instrução SQL fixa**, com parâmetros declarados. O modelo só preenche os parâmetros, nunca escreve SQL. Use para dar a um assistente acesso controlado a tabelas (consultas ou comandos) sem escrever um manipulador por ferramenta.

## Passo a passo

1. A ponte: `DBTools.DBModule` é o banco (o mesmo módulo do DBWare, com seu pool) e `DBTools.MCPServer` é o servidor MCP onde as ferramentas aparecem. O servidor MCP e o `TRALMCPModule` (em `/mcp`) são o mínimo; os fundamentos do servidor estão no [ConsoleApplication](../ConsoleApplication).
2. Uma ferramenta de consulta: `Tools.AddTool(nome, descrição, SQL)` e `Params.AddParam` para cada `:nome` do SQL. A resposta vem em `structuredContent` como `{"rows":[...]}` e a ferramenta sai marcada como somente leitura.
3. Uma ferramenta de comando: o mesmo, com `ReadOnly := False`. A resposta é `{"rowsAffected":n}` (quantas linhas o comando alterou).
4. `Publish` declara as ferramentas no servidor MCP.

O programa cria o SQLite `orders.db` ao lado do executável na primeira vez, com a tabela `orders` (`id`, `customer`, `status`, `total`).

## Como rodar

Pacotes: `PascalRAL`, `RALModuleMCPPackage`, `RALModuleMCPDBPackage`, `RALDBPackage`, o do acesso (`RALDBFireDACPackage` no Delphi, `raldbsqldbpackage` no Lazarus) e o motor (`IndyRAL` / `fpHTTPRAL`). Compile, execute (a primeira execução cria o banco e leva alguns segundos) e, de outro terminal. Os cabeçalhos são parte do protocolo MCP: `MCP-Protocol-Version` é a revisão do protocolo, `Mcp-Method` e `Mcp-Name` repetem o método (`tools/call`) e a ferramenta chamada para que um proxy possa roteá-los sem ler o corpo, e `_meta` leva, dentro do corpo, a versão do protocolo e as capacidades do cliente. Os `curl` são de bash; no Windows ponha o JSON do `-d` num arquivo e use `-d @arquivo.json` (as aspas simples do bash não existem no `cmd`):

```
curl -X POST localhost:8000/mcp -H "Content-Type: application/json" -H "MCP-Protocol-Version: 2026-07-28" -H "Mcp-Method: tools/call" -H "Mcp-Name: orders_by_status" -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"orders_by_status","arguments":{"status":"open"},"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}'
curl -X POST localhost:8000/mcp -H "Content-Type: application/json" -H "MCP-Protocol-Version: 2026-07-28" -H "Mcp-Method: tools/call" -H "Mcp-Name: ship_order" -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"ship_order","arguments":{"id":2},"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}'
```

ENTER encerra o servidor.

## O que aparece na tela

No programa:

```
MCP on http://127.0.0.1:8000/mcp  (database orders.db)
Press ENTER to finish
```

`orders_by_status` com `open`:

```
{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"{\"rows\":[{\"id\":1,\"customer\":\"Ana\",\"total\":120},{\"id\":2,\"customer\":\"Bruno\",\"total\":75.5}]}"}],"structuredContent":{"rows":[{"id":1,"customer":"Ana","total":120},{"id":2,"customer":"Bruno","total":75.5}]},"isError":false,"resultType":"complete",...}}
```

`ship_order` com `id` 2: `"structuredContent":{"rowsAffected":1}`. Para testar a injeção de SQL, repita o primeiro `curl` trocando `"status":"open"` por `"status":"x' or '1'='1"`: o valor é só um texto procurado, a resposta é `{"rows":[]}` e nada é executado a mais.

## Depois

Guia: [MCP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp). Para ferramentas escritas em Pascal e o cliente MCP, veja o [MCPExample](../MCPExample).
