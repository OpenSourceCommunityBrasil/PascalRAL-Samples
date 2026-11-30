# MCPTasksExample

Uma ferramenta **MCP** que demora (uma consulta pesada, um relatório) não deve segurar a chamada: com a extensão *tasks* do MCP, a chamada responde na hora com o número de uma **tarefa** (*task*), a ferramenta continua numa thread própria e o cliente pergunta o andamento com `tasks/get` até a tarefa terminar. O servidor limita quantas tarefas rodam ao mesmo tempo. Os fundamentos de um servidor MCP estão no [MCPExample](../MCPExample), que usa o mesmo motor; aqui o programa sobe o servidor e se chama sozinho.

## Passo a passo

1. A ferramenta `slow` é marcada com `Tool.RunAsTask := True`; o manipulador confere `ACall.Cancelled` a cada passo, para parar se o cliente cancelar (`tasks/cancel`) ou o servidor desligar. `MCP.MaxTasks` limita as tarefas rodando ao mesmo tempo no servidor (aqui 2) e `MCP.MaxTasksPerCaller` as de um mesmo chamador *identificado* (autenticado; sem autenticação todos são o mesmo chamador anônimo e só vale o `MaxTasks`). Passado o limite, a chamada é recusada com "Too many tasks".
2. O cliente declara que entende tarefas em `Client.Capabilities` (`{"extensions":{"io.modelcontextprotocol/tasks":{}}}`); sem isso a chamada só responderia quando a ferramenta terminasse.
3. Cada `CallTool` volta na hora com `resultType: task`, o `taskId` e o estado `working`. Duas tarefas rodam; a terceira passa do `MaxTasks` e é recusada.
4. `Client.Request('tasks/get', ...)` com o `taskId` (que vai também no cabeçalho `Mcp-Name`) devolve o estado: `working` até a tarefa terminar, depois `completed` com o `result` da ferramenta.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleMCPPackage`, `RALModuleJSONRPCPackage` e o do motor (`IndyRAL` no Delphi, `fpHTTPRAL` no Lazarus). Compile e execute; o programa sai sozinho quando as tarefas terminam. Porta padrão 8000; `--port=8001` muda.

## O que aparece na tela

```
MCP server on port 8123, at /mcp
call 1: task 70947293..., status working
call 2: task 6c4425f8..., status working
call 3: refused, Too many tasks
task 1: tasks/get = working
task 1: tasks/get = working
task 1: tasks/get = working
task 1: tasks/get = completed
task 1: worked 3 steps
task 2: tasks/get = completed
task 2: worked 3 steps
```

Os números das tarefas mudam a cada execução, e quantas linhas `working` aparecem depende do tempo.

## Depois

Guia: [MCP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) (seção Tarefas). Antes: [MCPExample](../MCPExample) (o servidor sem tarefas) e [MCPClientExample](../MCPClientExample) (o cliente).
