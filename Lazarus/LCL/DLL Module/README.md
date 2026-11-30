# DLL Module

Um **módulo em biblioteca**: um grupo de rotas compilado numa DLL (`module_sample`), que um programa hospedeiro (`server_bridge`, a "ponte") carrega e liga ao seu servidor. Use quando as rotas precisam ser instaladas, trocadas ou licenciadas à parte do programa, sem recompilá-lo. As duas partes se compilam separadas; entre elas só passa um contrato de três funções exportadas. O básico de um servidor está no [ConsoleApplication](../../Console/ConsoleApplication).

Esta pasta antes mostrava também JWT, Basic, Swagger, CORS e compressão na ponte; cada um desses recursos tem o seu exemplo (veja "Depois").

## Passo a passo

**A DLL (`module_sample`)**

1. O módulo é uma classe que descende de `TRALModuleRoutes` (`TModuleTest`) e cria as suas rotas no construtor com `CreateRoute`, como um servidor.
2. O contrato: a DLL exporta `start_module(servidor)` (cria o módulo e o liga com `Module.Server := servidor`), `desc_module` (um texto de descrição, como `PAnsiChar`, para que nenhuma `string` nem gerenciador de memória atravesse a fronteira) e `stop_module` (desliga e libera o módulo).

**A ponte (`server_bridge`)**

1. Declara os três tipos de função do contrato.
2. Carrega a DLL (`SafeLoadLibrary`) e acha as funções pelo nome (`GetProcAddress`). O arquivo é o primeiro argumento da linha de comando (padrão `module_sample.dll`).
3. Cria um servidor comum, entrega-o ao módulo com `start_module` e dá `Start`: as rotas do módulo passam a responder nele.
4. Ao terminar, `stop_module` vem antes de parar o servidor e de descarregar a biblioteca.

## Como rodar

Pacote: `PascalRAL` (mais o motor da ponte: `fphttpral`). **Compile a ponte e a DLL de modo que dividam o gerenciador de memória** (no Delphi, *Build with runtime packages*, já marcado nos `.dproj`; no Lazarus, a unidade `cmem` primeiro na cláusula `uses` dos dois programas, que já está lá): assim os dois lados usam a mesma cópia das classes do RAL e o mesmo gerenciador de memória, e é isso que torna seguro passar um `TRALServer` para dentro da DLL. Compile `module_sample` e `server_bridge`; coloque a DLL ao lado do `.exe` (ou passe o caminho) e execute. A DLL só carrega no Windows (no Linux a ponte carrega a `.so` equivalente); ENTER encerra. Em outro terminal:

```
curl localhost:8000/ping
```

## O que aparece na tela

Esta saída é da versão do Lazarus no Linux (a biblioteca é `libmodule_sample.so`; no Windows a mensagem é a mesma com `module_sample.dll`); a versão Delphi foi só compilada:

```
module loaded: Test module
server running on port 8000 (try /ping)
press ENTER to end application...
```

No `curl`: `pong from the DLL`. Um caminho sem rota (`/nada`) volta 404.

Se o arquivo não carrega: `cannot load <caminho>` e o programa sai.

## Depois

Guia: [Criando um módulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo). Os recursos que saíram desta pasta: [JWTAuthExample](../../Console/JWTAuthExample) (login com JWT), [ApiExportExample](../../Console/ApiExportExample) (Swagger/OpenAPI) e [CompressionExample](../../Console/CompressionExample) (compressão); o login Basic e o CORS são plugins do servidor: [BasicAuthExample](../../Console/BasicAuthExample) e [CORSExample](../../Console/CORSExample). Para um módulo dentro do mesmo programa, veja o [ModuleExample](../../Console/ModuleExample).
