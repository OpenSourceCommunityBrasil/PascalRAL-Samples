# ralwebmoduleexample

Um programa que já recebe os pedidos por um **módulo web do fcl-web** (um CGI, um servidor `fpHTTPApp`) pode entregá-los ao RAL. O `TRALWebModuleServer` não abre porta: ele responde o que o seu módulo recebe, com as rotas, a autenticação e os plugins de qualquer motor. Só Lazarus. O básico de um servidor está em [ConsoleApplication](../../Console/ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O `TRALWebModuleServer` é criado uma vez.
2. As rotas são as de qualquer motor: aqui `/ping` responde `pong`.
3. `Active := True` liga os plugins.
4. O módulo web entrega cada pedido com `HandleWebRequest`.

## Como rodar

Pacotes: `PascalRAL` e `webbrokerral`. Compile e rode `ralwebmoduleexample.lpi`, e abra `http://localhost:8080/ping`.

Para virar um CGI, troque `fpHTTPApp` por `fpCGI` e tire as linhas de `Application.Port` e `Application.Threaded`. Num CGI o programa começa de novo a cada pedido: o que fica na memória não chega ao seguinte.

## O que aparece na tela

Rodado no Linux (Lazarus 5.0, FPC 3.2):

```text
> GET http://localhost:8080/ping
200 OK  Content-Type: text/plain; charset=utf-8
  corpo: pong
> GET http://localhost:8080/nada
404 Not Found
8 pedidos ao mesmo tempo: 8 pong
```

Guia: [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache).
