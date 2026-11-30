# JWTAuthExample

Um *JWT* é um token assinado que o servidor entrega no login e o cliente manda em cada pedido (`Authorization: Bearer ...`), sem o servidor guardar sessão. Este exemplo tem a rota que entrega o token (`/gettoken`), uma rota que só abre com ele, e a troca de chave: cada chave tem um nome (`kid`), então dá para trocar a chave de assinatura sem derrubar quem já está logado. Use quando a API tem login e vários clientes.

Cliente e servidor ficam no mesmo programa, em memória (motor InProc). O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Servidor:** `TRALServerJWTAuth` com `Keys.AddSecret('2026-10', ...)`: a chave com seu nome (`kid`), que vai no cabeçalho de cada token.
2. **Quem recebe token:** `OnGetToken` lê o JSON do login (usuário e senha) e decide `AResult`; o que for posto em `AParams` (aqui o `Subject`) vai dentro do token.
3. **Sem token:** a rota `/me` responde 401.
4. **Cliente:** `TRALClientJWTAuth` com `Payload` (o JSON enviado a `/gettoken`) faz o login sozinho e manda o token; o exemplo mostra o cabeçalho do token, com o `kid`.
5. **Trocar a chave:** com `Keys.AddSecret('2026-11', ...)` a chave mais nova assina os tokens novos e a antiga continua conferindo os antigos.
6. **Aposentar a chave:** `Retired := True` na chave antiga e os tokens dela deixam de valer (401).

## Como rodar

Pacotes: `InProcRAL`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute.

## O que aparece na tela

```
without a token: 401
logged in: 200 hello ana
  token header: {"typ":"JWT","alg":"HS256","kid":"2026-10"}
new login: 200 hello ana
  token header: {"typ":"JWT","alg":"HS256","kid":"2026-11"}
old token: 200 hello ana
old token, key retired: 401
```

(Saída do Lazarus no Linux.)

## Depois

- Papéis nas rotas: [IdentityExample](../IdentityExample). Regras com claims: [AuthPolicyExample](../AuthPolicyExample). Segundo fator no login: [TOTPExample](../TOTPExample).
- Revogar tokens (`Revoke`, `RevokeAllFor`) e chaves RSA/EC: guia [Senhas, revogação e TOTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas) e [Autenticação](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao).
