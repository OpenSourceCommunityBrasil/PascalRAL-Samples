# MCPStdioExample

Um servidor **MCP** (Model Context Protocol, o protocolo pelo qual assistentes de IA chamam o seu código) pela **entrada e saída padrão**: é como um assistente (Claude Desktop, Claude Code, Cursor...) usa o seu programa quando ele mesmo o inicia, sem porta nem rede. As ferramentas, recursos e prompts são os mesmos do servidor HTTP: veja o [MCPExample](../MCPExample).

## Passo a passo

1. `TRALMCPServer` com duas ferramentas: `sum` (dois inteiros) e `time` (a hora do computador; chama `ACall.Progress`, que vira uma notificação quando o cliente pede progresso e o transporte transmite, como o stdio).
2. `TRALMCPStdio.Run` lê uma mensagem JSON por linha da entrada padrão, responde na saída padrão e volta quando a entrada fecha. **Nada além de mensagens MCP pode ir à saída padrão**, por isso o programa não escreve no console.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMCPPackage`. Compile. Para experimentar sem assistente, mande uma linha pelo terminal (no Windows, rode no `cmd` ou use o `type` de um arquivo com a linha):

```
echo '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"sum","arguments":{"a":2,"b":3},"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}' | RALMCPStdioExample.exe
```

Para um assistente, ponha o executável num arquivo de configuração no formato `mcpServers`:

```json
{
  "mcpServers": {
    "pascalral-exemplo": {
      "command": "C:\\caminho\\RALMCPStdioExample.exe"
    }
  }
}
```

## O que aparece na tela

```
{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"5"}],"isError":false,"resultType":"complete","_meta":{"io.modelcontextprotocol/serverInfo":{"name":"MCPStdioExample","version":"1.0"}}}}
```

## Depois

Guia: [MCP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp). Antes: [MCPExample](../MCPExample); para chamar um servidor: [MCPClientExample](../MCPClientExample).
