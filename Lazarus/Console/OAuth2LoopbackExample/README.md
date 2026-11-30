# OAuth2LoopbackExample

**Login de um programa de desktop pelo navegador** (RFC 8252, `TRALOAuth2Loopback`): o programa abre a página de login do servidor, o usuário entra lá, e o navegador volta para `http://127.0.0.1:8765/callback` com um código que o programa troca por um token. "Loopback" é esse endereço da própria máquina: o programa escuta nele só para receber a volta do navegador. A senha nunca passa pelo programa. Use em apps de desktop e de console que logam usuários.

**Rode o [OAuth2ServerExample](../OAuth2ServerExample) antes.** O servidor vem de `RAL_OAUTH2_HOST` e `RAL_OAUTH2_PORT` (padrão `127.0.0.1:8080`). Nesse servidor de exemplo não há tela de login: ele aprova o usuário `ana` sozinho. Num servidor de verdade o usuário digitaria a senha ali.

## Passo a passo

1. `TRALClientOAuth2` como cliente público: `ClientID` e `GrantType := ogtAuthorizationCode`, sem segredo.
2. Um servidor pequeno em `127.0.0.1:8765` recebe a volta do navegador (`Loopback.Server`, `Loopback.Path`).
3. `AuthorizationURL` monta o endereço de login, com PKCE (um segredo criado na hora, que impede outro programa de usar o código roubado) e `state` (um valor aleatório que prova que a volta é da sua própria tentativa); o programa o imprime e abre o navegador.
4. `WaitForCode` espera o navegador voltar com o código (até 60 s).
5. `SetAuthorizationCode` entrega o código; a próxima chamada o troca por um token e acessa `/orders`.

## Como rodar

Pacotes: `fphttpral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute com o servidor no ar. O programa tenta abrir o navegador do sistema. Sem navegador, ou com `RAL_NO_BROWSER=1`, só imprime o endereço: abra-o você mesmo, ou termine o fluxo na mão com `curl -L "<endereço>"`.

## O que aparece na tela

```
Open this address to log in:
http://127.0.0.1:8080/oauth/authorize?response_type=code&client_id=desktop&redirect_uri=...&scope=orders
The browser returned a code
GET /orders: 200 orders of ana
```

## Depois

Guias: [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao#oauth2) e [OpenID Connect](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/oidc). Próximo: [OIDCClientExample](../OIDCClientExample).
