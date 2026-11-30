# Basic Server (Lazarus)

Um servidor RAL dentro de um formulário LCL: o componente do motor (o *motor* é a biblioteca que abre a porta e fala HTTP) guarda a porta e as rotas, e um `TToggleBox` liga e desliga o servidor. Use como ponto de partida de uma aplicação gráfica que também serve uma API.

## As subpastas

O código é o mesmo nas quatro; muda só o componente do formulário.

| subpasta | motor | componente | pacote do motor | observação |
| --- | --- | --- | --- | --- |
| [`fpHttp`](fpHttp) | fpHTTP | `TRALfpHttpServer` | `fphttpral` | vem com o FPC; o mais simples |
| [`Indy`](Indy) | Indy | `TRALIndyServer` | `indyral` | |
| [`mORMot2`](mORMot2) | mORMot 2 | `TRALSynopseServer` | `SynopseRAL` | precisa do mORMot 2 |
| [`Sagui`](Sagui) | Sagui | `TRALSaguiServer` | `saguiral` | precisa da `libsagui` |

## Passo a passo

Os mesmos passos estão numerados no fonte (`unit1.pas`):

1. Coloque no formulário o componente do motor (no `.lfm`: `server`, `Port = 8000`).
2. Crie uma rota no `FormCreate`: `server.CreateRoute('ping', @PingReply)`.
3. O procedimento `PingReply` monta a resposta: `AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN)`. O tipo de conteúdo é explícito porque o padrão do `Answer` de dois argumentos é JSON.
4. Ao ligar o botão, chame `server.Start`.
5. Ao desligar, chame `server.Stop`.

Nenhum plugin: sem CORS, compressão ou autenticação.

## Como rodar

Abra o `.lpi` da subpasta (os pacotes `PascalRAL` e o do motor precisam estar instalados ou ligados), compile e execute. Clique em *Ligar* e, em outro terminal:

```
curl http://localhost:8000/ping
```

## O que aparece na tela

Uma janela com o botão *Ligar*/*Desligar* e a linha `ouvindo em http://localhost:8000/ping` (ou `parado`); o `curl` responde `pong`. Só foi compilado (o formulário não foi aberto numa sessão com tela).

## Depois

Guia: [qual motor usar](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Cliente para este servidor: [Basic Client](../Basic%20Client). Versões em Delphi: [VCL](../../../Delphi/VCL/Basic%20Server) e [FMX](../../../Delphi/FMX/Basic%20Server).
