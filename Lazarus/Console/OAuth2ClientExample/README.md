# OAuth2ClientExample

O **cliente OAuth2** (`TRALClientOAuth2`, fluxo `client_credentials`: o sistema se identifica com ID e segredo, sem usuário): pega o token no servidor de autorização, manda em toda chamada e pede outro antes de vencer, sem o programa fazer nada. Use para um sistema que chama a API de outro.

**Rode o [OAuth2ServerExample](../OAuth2ServerExample) antes.** O servidor vem de `RAL_OAUTH2_HOST` e `RAL_OAUTH2_PORT` (padrão `127.0.0.1:8080`).

## Passo a passo

1. Sem `Authentication`, a rota `/orders` responde 401.
2. `TRALClientOAuth2` com `TokenURL` (onde pedir o token), `ClientID`, `ClientSecret` e `Scope` (o que o token poderá fazer); `Client.Authentication := ...`. `RefreshMargin` é quantos segundos antes do vencimento o cliente já pede outro token.
3. A primeira chamada busca o token; a segunda reusa o mesmo.
4. O servidor dá a cada token 5 segundos de vida. Depois da espera o cliente renova sozinho e a chamada continua dando 200, mas o final do token que aparece na tela é outro: é a prova de que houve a troca.

## Como rodar

Pacotes: `fphttpral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute com o servidor no ar. A demo leva uns 7 segundos.

## O que aparece na tela

```
without a token: 401
first call: 200 orders of erp, token ...4oewiaNs
second call: 200 orders of erp, token ...4oewiaNs
waiting for the token to expire...
after the expiry: 200 orders of erp, token ...AewA8Na4
```

## Depois

Guia: [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao#oauth2). Próximo: [OAuth2LoopbackExample](../OAuth2LoopbackExample).
