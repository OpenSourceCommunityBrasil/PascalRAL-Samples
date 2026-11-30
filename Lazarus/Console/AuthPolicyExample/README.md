# AuthPolicyExample

Uma *política de autorização* é uma regra com nome: os papéis que a pessoa precisa ter e as *claims* (dados do usuário, como o departamento) que precisam ter certo valor. A rota aponta para a política pelo nome. Quem cuida delas é o `TRALAuthorizationPlugin`. Use quando só o papel não basta, ou quando a mesma regra vale para muitas rotas.

Cliente e servidor ficam no mesmo programa, em memória (motor InProc). Os papéis de uma rota sozinhos estão em [IdentityExample](../IdentityExample); o básico de um servidor, em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Criar a política:** `Policies.AddPolicy('sales', 'sales,admin')` no `TRALAuthorizationPlugin`: serve o papel `sales` ou `admin`.
2. **Pedir uma claim:** `Rule.Claims.Add('dept=sales|it')`: além do papel, a claim `dept` tem de ser `sales` ou `it`.
3. **Ligar na rota:** `CreateRoute(...).Policy := 'sales'`. Um nome que nenhuma política tem (aqui `sale`, um erro de digitação) é 403: nunca abre a rota por engano.
4. **Experimentar:** a ana e a bia passam; o caio tem o papel mas é do departamento errado; o dan não tem nem o papel.

## Como rodar

Pacotes: `inprocral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute.

## O que aparece na tela

```
ana on /report: 200 sales report for ana
bia on /report: 200 sales report for bia
caio on /report: 403
dan on /report: 403
ana on /typo: 403
```

(Saída do Lazarus no Linux.)

## Depois

- Guia: [Papéis e políticas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autorizacao).
- Papéis simples numa rota: [IdentityExample](../IdentityExample). Claims vindas de um token: [JWTAuthExample](../JWTAuthExample).
