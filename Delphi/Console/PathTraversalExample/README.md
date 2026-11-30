# PathTraversalExample

Um ataque clássico de *path traversal* pede um caminho como `/files/../../etc/passwd` para sair da pasta que o servidor quer mostrar. O PascalRAL se defende em duas etapas. Primeiro, antes de qualquer plugin, o servidor **resolve** os `../` simples do jeito da RFC 3986 (o padrão que define o endereço de uma URL): `/a/../b` chega às rotas como `/b`. Depois, o `TRALPathTraversalPlugin` **recusa com 403** o que não dá para resolver com segurança, como o ponto codificado (`%2e%2e`) e a barra invertida (`\`), que um módulo ou um servidor atrás de um proxy poderia ler como "subir uma pasta". Use o plugin em qualquer servidor que entregue arquivos ou repasse o caminho a outro sistema.

## Passo a passo

1. Um servidor InProc (sem porta; veja o [InProcTestExample](../InProcTestExample)) tem a rota `files` com `AllowURIParams := True`, que aceita qualquer caminho depois dela. O handler responde `ARequest.Query`: o caminho **como o servidor o recebeu**. O servidor em si é o do [ConsoleApplication](../ConsoleApplication).
2. A sonda pede os quatro caminhos, primeiro sem o plugin: um pedido normal (`files/readme.txt`), o `../` simples (`files/a/../b.txt`), o ponto codificado (`files/%2e%2e/secret.txt`) e a barra invertida (`files/..\secret.txt`).
3. `TRALPathTraversalPlugin.Create(vServer)` e `Server := vServer` ligam o plugin, e a sonda repete os quatro pedidos.

O cliente RAL também resolve o `../` simples antes de enviar, então `files/a/../b.txt` já sai do cliente como `/files/b.txt`: o que se vê na resposta é o que chegou ao servidor, e o plugin nunca vê o `../` simples. Por isso os dois casos que importam, `%2e%2e` e `\`, passam pelo cliente sem mudança e chegam ao servidor como foram escritos.

## Como rodar

Pacotes: `PascalRAL` e `InProcRAL` (`inprocral` no Lazarus). Compile e execute; não abre porta.

## O que aparece na tela

```
-- no plugin
files/readme.txt -> 200 (the server saw /files/readme.txt)
files/a/../b.txt -> 200 (the server saw /files/b.txt)
files/%2e%2e/secret.txt -> 200 (the server saw /files/%2e%2e/secret.txt)
files/..\secret.txt -> 200 (the server saw /files/..\secret.txt)
-- with TRALPathTraversalPlugin
files/readme.txt -> 200 (the server saw /files/readme.txt)
files/a/../b.txt -> 200 (the server saw /files/b.txt)
files/%2e%2e/secret.txt -> 403
files/..\secret.txt -> 403
```

Sem o plugin, os dois caminhos disfarçados chegam intactos ao handler (e a um módulo que lesse arquivos, seriam um perigo). Com o plugin, o pedido normal e o `../` já resolvido passam; os disfarçados levam 403.

## Depois

Guia: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Outros plugins de proteção: [IPListExample](../IPListExample), [BruteForceExample](../BruteForceExample) e [FloodExample](../FloodExample).
