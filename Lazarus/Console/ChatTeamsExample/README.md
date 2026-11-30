# ChatTeamsExample

Um bot no Microsoft Teams com o `TRALChatTeams`, que fala o protocolo do Azure Bot direto, sem SDK. No Teams quem chama é a Microsoft: o bot precisa de um servidor com HTTPS público (um endereço `https://` com certificado válido, alcançável da internet). Use quando a empresa trabalha no Teams.

## O que você precisa

Um Azure Bot *single-tenant* seu (registrado para uma só organização do Azure, a sua): App ID em `RAL_TEAMS_APP_ID`, Tenant ID em `RAL_TEAMS_TENANT_ID` e o segredo em `RAL_TEAMS_SECRET` (não é escrito na tela). O *Messaging endpoint* é o campo do recurso Azure Bot onde você diz a que endereço a Microsoft deve enviar as mensagens; ponha ali o endereço **HTTPS público** do programa mais `/teams`. O programa escuta na porta 3978 (`RAL_TEAMS_PORT`), só em HTTP; para ter o HTTPS público, coloque na frente um túnel (por exemplo `cloudflared` ou `ngrok`, que dão um endereço `https://...` que encaminha à sua máquina) ou um proxy reverso com certificado (nginx, Caddy), e use esse endereço no Azure. O caminho completo está na wiki: [Chatbot no Microsoft Teams](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-teams). Para o bot aparecer no Teams, no recurso Azure Bot abra *Channels* e adicione *Microsoft Teams*, ou monte um pacote de app (um `.zip` com um `manifest.json` que traz o App ID do bot) no Teams Developer Portal e instale-o (*Apps > Gerenciar seus apps > Carregar um app*). Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô recebe a mensagem em `OnMessage` e responde com `Bot.Reply`.
2. O canal (`TRALChatTeams`) leva `AppId`, `TenantId` e o segredo (`TokenSource := tsEnvironment`).
3. O `TRALChatWebhookModule` dá a cada canal a sua rota no servidor (`/teams`); o canal confere o JWT de cada atividade antes de o robô ver a mensagem, e o que não confere recebe 401.
4. `Server.Active := True` abre a porta; a resposta vai para o `serviceUrl` que a própria atividade indica.

O resto (o robô, as rotas) está em [ChatBotExample](../ChatBotExample). Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, `RALModuleChatTeamsPackage`, um motor de servidor e de cliente (`fphttpral` no Lazarus, `Indy` e `netHTTP` no Delphi), `RALNetPackage` e `PascalRAL`. Compile, defina as variáveis e execute.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
Set RAL_TEAMS_APP_ID, RAL_TEAMS_TENANT_ID and RAL_TEAMS_SECRET: create a single-tenant Azure Bot (see the README). Nothing was connected.
```

Com elas o programa escreve `Messaging endpoint to give Azure: <public https address>/teams (local port 3978). Press Enter to stop.` e mostra `received: ...` a cada mensagem (não provado aqui: exige o Azure).

## Depois

Guia: [Chatbot no Microsoft Teams](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-teams). Exemplos parecidos: [ChatDiscordExample](../ChatDiscordExample), [ChatSlackExample](../ChatSlackExample).
