# Basic Server (VCL)

Um servidor RAL dentro de um formulário VCL: o componente do motor (o *motor* é a biblioteca que abre a porta e fala HTTP) guarda a porta e as rotas, e um interruptor liga e desliga o servidor. Use como ponto de partida de uma aplicação gráfica que também serve uma API.

## As subpastas

O código é o mesmo nas três; muda só o componente colocado no formulário.

| subpasta | motor | componente | pacote do motor | observação |
| --- | --- | --- | --- | --- |
| [`Indy`](Indy) | Indy | `TRALIndyServer` | `IndyRAL` | vem com o Delphi |
| [`mORMot2`](mORMot2) | mORMot 2 | `TRALSynopseServer` | `SynopseRAL` | precisa do mORMot 2 no caminho de busca |
| [`Sagui`](Sagui) | Sagui | `TRALSaguiServer` | `SaguiRAL` | precisa da `libsagui` ao lado do executável |

## Passo a passo

Os mesmos passos estão numerados no fonte (`Principal.pas`):

1. Coloque no formulário o componente do motor (no `.dfm`: `Server`, `Port = 8000`).
2. Crie uma rota no `FormCreate`: `Server.CreateRoute('ping', Ping)`, um nome e o procedimento que responde.
3. O procedimento `Ping` monta a resposta: `AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN)`.
4. Ao ligar o interruptor, leia a porta da tela e chame `Server.Start`.
5. Ao desligar, chame `Server.Stop`.

O servidor não tem nenhum plugin: sem CORS, compressão ou autenticação. Cada um desses recursos tem o seu exemplo.

## Como rodar

Instale os pacotes `PascalRAL`, o do motor escolhido e, para abrir o formulário no designer, `PascalRALDsgn`. Abra o `.dproj` da subpasta, compile e execute. Ligue o interruptor e, em outro terminal:

```
curl http://localhost:8000/ping
```

(no Windows, `curl.exe` vem com o sistema; no PowerShell use `curl.exe`, porque `curl` é um alias de outro comando).

## O que aparece na tela

Uma janela com o campo *Port* (8000), o interruptor e, embaixo, o endereço (`http://localhost:8000/ping`) ou `Offline`. O `curl` responde `pong`. Este exemplo só foi compilado (o formulário não foi aberto numa sessão com tela).

## Depois

Guia: [qual motor usar](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Um cliente para este servidor: [Basic Client](../Basic%20Client). O servidor sem formulário: [ConsoleApplication](../../Console/ConsoleApplication). Versões em outras IDEs: [FMX](../../FMX/Basic%20Server) e [Lazarus](../../../Lazarus/LCL/Basic%20Server).
