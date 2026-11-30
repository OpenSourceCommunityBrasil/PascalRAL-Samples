# ralapacheexample

Um módulo do **Apache 2.4** é uma biblioteca que o Apache carrega uma vez e chama a cada pedido. Com o `TRALWebBrokerServer` (sobre o `custapache24` do fcl-web, a ponte do FPC para o Apache), o servidor do RAL fica ativo enquanto a biblioteca estiver carregada. Use para hospedar a API no Apache. Só Lazarus. O básico de um servidor está em [ConsoleApplication](../../Console/ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. Um `TRALWebBrokerServer` por biblioteca, ativo do carregamento até a descarga.
2. As rotas são as de qualquer motor: aqui `/ping` responde `pong`.
3. `Active := True`.
4. `RALApacheStart(ral_module, 'ral_module', 'ral-handler')` registra o módulo e o nome do handler no Apache.

## Como rodar

Pacotes: `PascalRAL` e `webbrokerral`. Compile a biblioteca `ralapacheexample.lpi` (no Linux ela precisa de código relocável, `-Cg`, já ligado no projeto) e, no `httpd.conf`:

```apache
LoadModule ral_module /caminho/libralapacheexample.so
<Location /ral>
  SetHandler ral-handler
</Location>
```

Reinicie o Apache e abra `http://localhost/ral/ping` (ou `curl http://localhost/ral/ping`).

## O que aparece na tela

Rodado no Apache 2.4.71 Win64 (Apache Lounge) do Windows 10, com a biblioteca compilada pelo FPC 3.3.1 Win64 e carregada por `LoadModule ral_module C:/.../ralapacheexample.dll`, `Listen 8088`:

```text
> GET http://localhost:8088/ral/ping
200 OK  Content-Type: text/plain; charset=utf-8
  corpo: pong
> GET http://localhost:8088/ral/nada
404 Not Found
50 x GET /ral/ping: 50 pong
POST /ral/ping com 100 KB -> 200 pong
```

Nenhum processo filho do Apache caiu durante o teste.

Com o FPC 3.2.x a biblioteca compila, mas todo pedido derruba o filho do Apache: o `custapache24` do fcl-web 3.2 não passa o método do pedido ao `TRequest` (`EHTTP: No REQUEST_METHOD passed from server.`), o que o FPC 3.3.1 já corrige. No Windows o lazbuild grava a biblioteca como `ralapacheexample.exe`: é a DLL, renomeie para `.dll` antes do `LoadModule`. O Apache e o FPC têm de ser da mesma arquitetura (o Apache Lounge Win64 pede o FPC `x86_64-win64`).

## Depois

Guia: [IIS e Apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache). Vizinho: [RALISAPIExample](../../../Delphi/Web/ISAPIExample) (a extensão ISAPI, em Delphi).
