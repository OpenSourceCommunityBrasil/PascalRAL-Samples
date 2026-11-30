# IdentityExample

Mostra quem está chamando e o que essa pessoa pode fazer. Quando um autenticador (o plugin que confere o login) aceita um pedido, ele preenche `ARequest.Identity`: o nome e os *papéis* (roles, rótulos como `admin` ou `sales` que o servidor dá a cada usuário). Cada rota pode exigir um papel; quem não o tem recebe 403. Use quando partes diferentes da API são para pessoas diferentes.

Cliente e servidor ficam no mesmo programa, ligados em memória pelo motor InProc, então não há porta. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Dizer os papéis:** o evento `OnGetRoles` do `TRALServerBasicAuth` roda depois que o login foi aceito e recebe a `Identity`; `AddRoles('admin,sales')` dá os papéis ao usuário (aqui, a ana tem `admin` e `sales`; a bia, só `sales`).
2. **Exigir um papel:** `CreateRoute('admin', ...).RequireRoles('admin')` faz a rota recusar com 403 quem não tem o papel.
3. **Ler a identidade no handler:** `ARequest.Identity.Name` e `ARequest.Identity.HasRole('admin')`.
4. **Experimentar:** as mesmas chamadas com dois usuários; os papéis decidem.

## Como rodar

Pacotes: `inprocral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute.

## O que aparece na tela

```
ana on /profile: 200 user ana, admin: True
bia on /profile: 200 user bia, admin: False
ana on /admin: 200 the admin area
bia on /admin: 403
```

(Saída do Lazarus no Linux.)

## Depois

- Regras que olham também as claims (dados do usuário, como o departamento): [AuthPolicyExample](../AuthPolicyExample).
- Login que entrega um token: [JWTAuthExample](../JWTAuthExample). Lista de senhas: [PasswordListExample](../PasswordListExample). Segundo fator: [TOTPExample](../TOTPExample).
- Login por um provedor externo (OpenID Connect): [OIDCClientExample](../OIDCClientExample).
- Guia: [Papéis e políticas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autorizacao).
