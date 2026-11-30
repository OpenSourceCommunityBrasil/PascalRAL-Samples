# OIDCClientExample

**Login OpenID Connect** (OIDC, uma camada de identidade sobre o OAuth2) de um programa de console (`TRALClientOIDCAuth`, fluxo de dispositivo, RFC 8628): o programa mostra um código, o usuário o digita no celular ou em outro computador, e o programa recebe os tokens e fica sabendo quem entrou. Use em programas sem navegador, ou ao lado de um provedor como Keycloak, Auth0 ou Okta.

Precisa de um provedor OpenID de verdade, pelas variáveis de ambiente:

- `RAL_OIDC_ISSUER`, o endereço do provedor (o "emissor"), por exemplo `https://sso.example.com/realms/shop`;
- `RAL_OIDC_CLIENT_ID`, um cliente do provedor com o fluxo de dispositivo ligado;
- `RAL_OIDC_CLIENT_SECRET`, só para cliente confidencial.

Sem as duas primeiras, o programa diz o que falta e termina com código 0. Com o provedor fora do ar, o `StartDeviceFlow` devolve False e o programa mostra o motivo. Para testar de verdade sem conta em nuvem, suba um Keycloak local (`docker run -p 8080:8080 -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak start-dev`), crie um realm e um cliente com o fluxo de dispositivo ligado. Esse caminho não foi percorrido ao escrever este exemplo.

## Passo a passo

1. `Issuer` e `ClientID`: todos os endereços vêm do documento de descoberta, um JSON que todo provedor OpenID publica em `<Issuer>/.well-known/openid-configuration` com as suas rotas.
2. `StartDeviceFlow` pede ao provedor o código do usuário e o endereço onde digitá-lo.
3. `WaitDeviceFlow` espera o usuário aprovar (até 5 minutos).
4. `IdClaims` diz quem entrou (são os dados do `id_token`, o token que prova a identidade do usuário); `Client.Authentication := Auth` manda o Bearer (o token de acesso, no cabeçalho `Authorization: Bearer ...`) daqui em diante e renova sozinho.

## Como rodar

Pacotes: `fphttpral`, `PascalRAL` e `RALPluginAuthPackage`. Compile e execute com as variáveis acima.

## O que aparece na tela

Sem variáveis (o único caso provado aqui, sem provedor):

```
Nothing to do: set RAL_OIDC_ISSUER and RAL_OIDC_CLIENT_ID (and RAL_OIDC_CLIENT_SECRET for a confidential client).
```

Com um provedor, o formato esperado é:

```
Open https://sso.example.com/realms/shop/device and type the code ABCD-EFGH
Logged in as ana (sub 7c1e...)
```

## Depois

Guia: [OpenID Connect](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/oidc#no-cliente-desktop-console-servico).
