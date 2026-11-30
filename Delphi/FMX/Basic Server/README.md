# Basic Server (FMX)

Um servidor RAL dentro de um formulário FireMonkey: o componente do motor (o *motor* é a biblioteca que abre a porta e fala HTTP) guarda a porta e as rotas, e um `TSwitch` liga e desliga o servidor. Use como ponto de partida de uma aplicação gráfica multiplataforma que também serve uma API.

## As subpastas

| subpasta | motor | componente | pacote do motor |
| --- | --- | --- | --- |
| [`Indy`](Indy) | Indy | `TRALIndyServer` | `IndyRAL` |

Só há o Indy neste formulário. Para outro motor, troque o componente e a unidade do `uses` (o restante do código não muda): a lista de motores com formulário pronto está em [VCL/Basic Server](../../VCL/Basic%20Server).

## Passo a passo

Os mesmos passos estão numerados no fonte (`Principal.pas`):

1. Coloque no formulário o componente do motor (no `.fmx`: `RALIndyServer1`, `Port = 8000`).
2. Crie uma rota no `FormCreate`: `RALIndyServer1.CreateRoute('ping', Ping)`.
3. O procedimento `Ping` monta a resposta: `AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN)`.
4. Ao ligar o `TSwitch`, leia a porta da tela e chame `Start`.
5. Ao desligar, chame `Stop`.

Nenhum plugin: sem CORS, compressão ou autenticação.

## Como rodar

Instale `PascalRAL`, `IndyRAL` e (para o designer) `PascalRALDsgn`. Abra `Indy/BasicServer.dproj`, compile, execute, ligue o interruptor e, em outro terminal:

```
curl http://localhost:8000/ping
```

(no PowerShell, `curl.exe`).

## O que aparece na tela

Uma janela com o campo *Port* (8000), o interruptor e o endereço `http://localhost:8000/ping` ou `Offline`; o `curl` responde `pong`. Só foi compilado (o formulário não foi aberto numa sessão com tela).

## Depois

Guia: [qual motor usar](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Cliente para este servidor: [Basic Client](../Basic%20Client). Versões em outras IDEs: [VCL](../../VCL/Basic%20Server) e [Lazarus](../../../Lazarus/LCL/Basic%20Server).
