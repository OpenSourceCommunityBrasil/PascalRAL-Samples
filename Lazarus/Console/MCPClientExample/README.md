# MCPClientExample

O cliente **MCP** do PascalRAL 2.0 (`TRALMCPClient`): lista e chama as ferramentas de um servidor MCP, lê um recurso e pega um prompt. Use para o seu programa consumir qualquer servidor MCP, o do PascalRAL ou outro.

## Passo a passo

1. O transporte é um `TRALClient` com o endereço do servidor, vindo de `RAL_MCP_HOST` e `RAL_MCP_PORT` (padrão `127.0.0.1:8000`, o do [MCPExample](../MCPExample)); o módulo está em `/mcp`.
2. `Capabilities` diz o que este cliente sabe fazer (aqui, responder a um pedido de entrada, a *elicitação*) e `OnInputRequest` responde: quando a ferramenta `greet` é chamada sem nome, o servidor pede o nome e o cliente devolve `Maria`.
3. `ListTools` lista; `CallTool(nome, argumentos)` chama e devolve o resultado (quem chama libera).
4. `ReadResource` lê um recurso pelo endereço e `GetPrompt` pega um prompt com seus argumentos.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleMCPPackage` e o do motor (`fphttpral`). **Rode o MCPExample antes.** Para outra máquina ou porta, `export RAL_MCP_HOST=... RAL_MCP_PORT=...` (no Windows `cmd`, `set RAL_MCP_HOST=...`). Sem resposta do servidor, o programa diz o que fazer e termina com código 0.

## O que aparece na tela

```
tools listed: 2
sum({"a": 2, "b": 3}) = 5
greet({"name": "John"}) = Hello, John!
greet({}) = Hello, Maria!
app://config = {"mode": "example", "version": 1}
review_code = Review the code below and point out errors:
x := 1;
```

## Depois

Guia: [MCP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp). Antes: [MCPExample](../MCPExample).
