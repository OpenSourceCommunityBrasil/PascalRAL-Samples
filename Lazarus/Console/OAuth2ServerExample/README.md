# OAuth2ServerExample

Um **servidor de autorização OAuth2** (`TRALServerOAuth2`): ele emite tokens de acesso (uma chave temporária que o cliente manda em cada chamada), e o mesmo servidor protege uma rota com eles. Use quando vários sistemas (ou programas de desktop) precisam entrar na sua API sem guardar a senha de ninguém. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

Dois clientes são conhecidos:

- `erp`, um sistema com segredo, que pede o token direto ao servidor (fluxo `client_credentials`);
- `desktop`, um programa sem segredo que manda o usuário pelo navegador para entrar e recebe um código de volta (fluxo `authorization_code`). Ele usa PKCE: um segredo criado na hora, que impede que outro programa roube o código.

A concessão por senha não existe no RAL, de propósito.

## Passo a passo

1. `TRALServerOAuth2` com `SignSecretKey` (a chave que assina os tokens), `AccessTokenLifetime` (5 s, curto para a demo) e `OnValidateClient`, que diz quais clientes e segredos valem. Aqui a chave está escrita no código só por ser uma demo: num servidor de verdade ela vem de configuração e nunca vai para o repositório.
2. Para o fluxo do navegador: `RedirectURIs` (os endereços para onde o código pode voltar, comparados letra por letra) e `OnAuthorize`, onde um servidor de verdade mostra a tela de login (a demo aprova `ana` de uma vez, sem tela). O `scope` (escopo) é a lista do que o token pode fazer, aqui `orders`.
3. `Server := ...` liga o plugin: ele cria `/oauth/token`, `/oauth/authorize` e os outros endereços, e confere o token de quem chama `/orders`.

## Como rodar

Pacotes: `fphttpral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute (motor fpHTTP). Porta padrão 8080; `--port=8081` muda. Enter encerra. Deixe-o rodando e rode o [OAuth2ClientExample](../OAuth2ClientExample) ou o [OAuth2LoopbackExample](../OAuth2LoopbackExample).

## O que aparece na tela

```
OAuth2 server on port 8080: POST /oauth/token, GET /oauth/authorize, GET /orders
Press Enter to stop
```

Sem token, `curl -i http://127.0.0.1:8080/orders` responde 401.

## Depois

Guia: [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao#oauth2). Próximos: [OAuth2ClientExample](../OAuth2ClientExample) (sistema com sistema) e [OAuth2LoopbackExample](../OAuth2LoopbackExample) (login pelo navegador).
