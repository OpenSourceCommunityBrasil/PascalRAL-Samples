# ChatGatewayExample

WhatsApp por um *gateway* (um programa intermediário que fala com o WhatsApp e oferece uma API REST) não oficial (Evolution API, WPPConnect, Z-API) com o `TRALChatGateway`: o gateway entrega cada mensagem ao *webhook* do programa (um endereço HTTP seu que ele chama quando algo acontece) e o robô responde pela API REST dele.

> [!WARNING]
> **Aviso de banimento.** Gateways de WhatsApp não oficiais **violam os termos do WhatsApp** e o número pode ser **banido**, mais ainda com envio em massa. Use um número de teste, **nunca o principal**; para volume real use a [API oficial](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-whatsapp). O programa repete o aviso na tela ao iniciar.

## O que você precisa

Um gateway seu já no ar, com um número de teste pareado (Evolution API v2 neste exemplo): `RAL_GATEWAY_URL` (por exemplo `http://localhost:8081`), `RAL_GATEWAY_INSTANCE`, `RAL_GATEWAY_APIKEY` (a apikey da instância) e `RAL_GATEWAY_SECRET` (um segredo que você escolhe e configura nos `headers` do webhook da instância, no cabeçalho `X-Webhook-Secret`). Nada disso é escrito na tela. Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô recebe a mensagem em `OnMessage` e responde com `Bot.Reply`.
2. `Profile := gpEvolution` (`gp` de *gateway profile*) preenche os endereços e campos do gateway; `BaseUrl` e `Instance` dizem qual é o seu. Para outro gateway troque o perfil (`gpWPPConnect`, `gpZAPI`).
3. `Verification.Secret` é quem pode chamar o webhook: um segredo em cabeçalho, comparado em tempo constante. Sem ele todo pedido é recusado (401).
4. Um `TRALChatWebhookModule` dá ao canal a rota `/gateway` no servidor; aponte o webhook do gateway para ela (porta 8080, ou `RAL_GATEWAY_PORT`).

O resto (o robô, as rotas) está em [ChatBotExample](../ChatBotExample). Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, um motor de servidor e de cliente (`fphttpral` no Lazarus, `Indy` e `netHTTP` no Delphi) e `PascalRAL`. Compile, defina as variáveis e execute.

## O que aparece na tela

Sem as variáveis:

```
WARNING: unofficial WhatsApp gateways can get the number BANNED. Use a test number, never your main one.
Set RAL_GATEWAY_URL, RAL_GATEWAY_INSTANCE, RAL_GATEWAY_APIKEY and RAL_GATEWAY_SECRET (see the README). Nothing was connected.
```

Com valores falsos (nada é enviado a gateway nenhum), o webhook local responde como esperado:

```
WARNING: unofficial WhatsApp gateways can get the number BANNED. Use a test number, never your main one.
Webhook for the gateway: http://<this machine>:8080/gateway. Press Enter to stop.
```

O teste do webhook, com o programa rodando (a porta padrão é 8080; com `RAL_GATEWAY_PORT` a saída mostra a escolhida):

```
curl -s -o /dev/null -w "%{http_code}\n" -X POST localhost:8080/gateway -d "{}"
curl -s -o /dev/null -w "%{http_code}\n" -X POST localhost:8080/gateway -H "X-Webhook-Secret: <o segredo>" -d "{}"
```

Sem o cabeçalho a resposta é `401`; com o segredo certo, `200`. No Windows use as mesmas linhas no `cmd` com `"%%{http_code}\n"` (dobrando o `%`) ou simplesmente `curl -i` e leia a primeira linha. A conversa de verdade com o WhatsApp não foi provada aqui (exige um gateway e um número de teste).

## Depois

Guia: [Gateways REST](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-gateway). Alternativas: [ChatWhatsAppWebExample](../ChatWhatsAppWebExample) (sem gateway, também não oficial) e a API oficial.
