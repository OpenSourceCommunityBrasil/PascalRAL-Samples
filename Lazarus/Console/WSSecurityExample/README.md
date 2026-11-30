# WSSecurityExample

**WS-Security** é a forma que o SOAP tem de pedir login: o cliente manda, no cabeçalho do envelope, um `UsernameToken` com o usuário e a senha. Aqui a senha vai só em **resumo** (*digest*, um hash com número aleatório e hora), então ela nunca viaja. Use quando um serviço SOAP precisa saber quem chamou. Servidor e cliente rodam no mesmo processo pelo motor InProc (`inproc://calc`), sem abrir porta; o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. O autenticador `TRALServerWSSecurityAuth` é um plugin do servidor (`Server.Authentication`). `PasswordTypes := [wptDigest]` aceita só o resumo: a senha em texto é recusada.
2. `OnGetPassword` é onde o servidor pergunta à aplicação qual é a senha do usuário (num serviço de verdade, a tabela de usuários).
3. A operação sabe quem entrou por `ARequest.Core.Identity.Name`.
4. No cliente (`TRALSOAPClient`), `Security.UserName`, `Password` e `PasswordType` fazem o `Call` mandar o login no cabeçalho. Senha errada, ou senha em texto, volta como a falha SOAP `wsse:FailedAuthentication`.
5. No fim, o `Body` da resposta sai na forma canônica exclusiva (C14N, `RALXMLC14N`), a forma que uma assinatura XML resume.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL`, `RALModuleXMLPackage` e `RALModuleSOAPPackage`. Compile e execute; o programa termina sozinho.

## O que aparece na tela

```
alice: 5 (logged in as alice)
  canonical Body: <soap:Body xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><AddResponse xmlns="urn:calc"><AddResult>5</AddResult><User>alice</User></AddResponse></soap:Body>
bob: 5 (logged in as bob)
  canonical Body: <soap:Body xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><AddResponse xmlns="urn:calc"><AddResult>5</AddResult><User>bob</User></AddResponse></soap:Body>
alice: refused - The security token could not be authenticated or authorized.
alice: refused - The security token could not be authenticated or authorized.
```

As duas últimas linhas são a senha errada e a senha em texto.

## Depois

Guias: [WS-Security](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/ws-security) e [XML](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/xml). Exemplos vizinhos: [XMLExample](../XMLExample) e [WSDLExportExample](../WSDLExportExample).
