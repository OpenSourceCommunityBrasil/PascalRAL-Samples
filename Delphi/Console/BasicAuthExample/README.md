# BasicAuthExample

Login Basic (RFC 7617): o cliente manda `Authorization: Basic` com usuário e senha, e o servidor
confere. Sem senha ou com senha errada ele responde 401 com `WWW-Authenticate`. É o esquema mais
simples; use sobre HTTPS, porque a senha viaja só codificada em base64.

## Passo a passo

1. `TRALServerBasicAuth` com `UserName` e `Password` fixos, ligado ao servidor.
2. `TRALClientBasicAuth` no cliente (`Client.Authentication`), com o mesmo `UserName` e `Password`.
   Sem ele, ou com a senha errada, o pedido recebe 401 e o desafio `WWW-Authenticate: Basic`.
3. Uma rota com `.SkipAuth([amGET])` fica aberta: responde 200 sem senha.

O servidor em si é o do [ConsoleApplication](../ConsoleApplication); a sonda (um cliente do próprio
programa, pelo motor InProc, sem porta) pede `secret` sem senha, com a certa e com a errada, e
`open` sem senha.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginAuthPackage`. Compile e execute; não abre porta.

## O que aparece na tela

```
no password -> 401  WWW-Authenticate: Basic realm="RAL Basic"
SkipAuth route, no password -> 200
right password -> 200
wrong password -> 401  WWW-Authenticate: Basic realm="RAL Basic"
```

## Depois

Guias: [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Vários usuários com a
senha guardada como hash: [PasswordListExample](../PasswordListExample). Outro esquema: [JWTAuthExample](../JWTAuthExample).
