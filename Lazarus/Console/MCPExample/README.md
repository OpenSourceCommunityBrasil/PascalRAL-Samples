# MCPExample

Um servidor **MCP** (Model Context Protocol, o protocolo pelo qual assistentes de IA chamam o seu código) sobre HTTP, com o PascalRAL 2.0. O servidor oferece *ferramentas* (funções que o assistente pode chamar), um *recurso* (dados que ele pode ler) e um *prompt* (um pedido pronto). Use para dar a um assistente acesso controlado ao seu sistema. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

**Só a revisão `2026-07-28` do protocolo é falada.** Um cliente que peça outra versão recebe o erro -32022 (versão não suportada).

## Passo a passo

1. Uma ferramenta: `MCP.Tools.AddTool(nome, descrição, manipulador)` e um `Params.AddParam` por parâmetro. `sum` soma dois inteiros. `greet` tem o parâmetro `name` opcional: se não vier, a chamada termina pedindo o nome ao cliente (`ACall.Elicit`, a *elicitação*), e o cliente chama de novo com a resposta (`ACall.InputResponse`).
2. Um recurso (`Resources.AddResource`, com um endereço `app://config`) e um prompt (`Prompts.AddPrompt`, com o argumento `code`). Os manipuladores rodam nas threads do servidor: não escreva no console de dentro deles.
3. `TRALMCPModule` serve tudo em `/mcp`. `AllowedOrigins` lista as *origens* (esquema, nome e porta) de páginas de navegador que podem chamar o servidor; vazia, só páginas desta máquina passam. Quem não é navegador (um assistente, o `curl`) não manda origem e passa sempre.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleMCPPackage`, `RALModuleJSONRPCPackage` e o do motor (`fphttpral`). Compile e execute; ENTER encerra. Porta padrão 8000; `--port=8001` muda. Chame-o com o [MCPClientExample](../MCPClientExample) ou com o `curl` (no Windows, use o `curl.exe` do sistema):

```
curl -X POST http://localhost:8000/mcp -H "Content-Type: application/json" \
  -H "MCP-Protocol-Version: 2026-07-28" -H "Mcp-Method: tools/call" -H "Mcp-Name: sum" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"sum","arguments":{"a":2,"b":3},"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}'
```

O `_meta` com a versão e as capacidades do cliente é obrigatório em toda requisição (o servidor não guarda sessão), e os cabeçalhos `MCP-Protocol-Version`, `Mcp-Method` e `Mcp-Name` têm de bater com o corpo, senão a resposta é o erro -32020. A resposta traz `"text":"5"`.

## O que aparece na tela

```
MCP server on port 8000, at /mcp
Press ENTER to stop
```

## Depois

Guia: [MCP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp). Próximos: [MCPClientExample](../MCPClientExample) (chamar este servidor), [MCPStdioExample](../MCPStdioExample) (o assistente inicia o programa), [MCPDBToolsExample](../MCPDBToolsExample) (ferramentas que consultam um banco) e [MCPTasksExample](../MCPTasksExample) (uma ferramenta demorada que roda como tarefa).
