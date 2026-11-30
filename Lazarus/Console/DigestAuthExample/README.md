# DigestAuthExample

Autenticação **Digest** (RFC 7616): o cliente prova que sabe a senha sem mandar a senha, só um resumo (hash) dela. "Autenticação" é o servidor conferir quem está chamando. Use quando o cliente já fala Digest (equipamentos, scripts) ou quando não há HTTPS; para a maioria das APIs, JWT ou OAuth2 servem melhor.

Servidor e cliente rodam no mesmo programa pelo motor InProc. O **motor** é a biblioteca que faz a comunicação HTTP; o InProc liga cliente e servidor no mesmo processo, sem porta e sem rede. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. `TRALServerDigest` com `UserName` e `Password` e ligado ao servidor (`Server := ...`): a partir daí toda rota pede login.
2. Um cliente sem `Authentication` recebe 401 com o desafio (um número de uso único que o cliente precisa misturar à senha).
3. `TRALClientDigest` com o mesmo usuário e senha: o cliente responde ao desafio com um hash e a chamada passa (200).
4. Com senha errada o servidor recusa (401).

## Como rodar

Pacotes: `inprocral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute.

## O que aparece na tela

```
without a password: 401
with the password: 200 the vault is open
with a wrong password: 401
```

## Depois

Guia: [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao#digest). Próximo: [OAuth2ServerExample](../OAuth2ServerExample).
