# Basic Client (VCL)

Um cliente RAL dentro de um formulário VCL: um `TRALClient` (o componente que chama a API) e quatro botões que fazem um `GET` no servidor do exemplo [Basic Server](../Basic%20Server). Use como ponto de partida de um cliente gráfico; o motor é o Indy, que vem com o Delphi.

## Passo a passo

Os mesmos passos estão numerados no fonte (`Principal.pas`):

1. No formulário (`Principal.dfm`): `cliente` (`TRALClient`, `EngineType = 'Indy'`). O endereço do servidor, `http://localhost:8000`, está só no código: é a atribuição a `BASEURL` em `FormCreate`.
2. Cada botão aponta `cliente.BaseURL.Text` para o servidor e chama `Call`, que faz o `Get` da rota: *Clientes* chama `/clientes` e, antes, manda o cabeçalho `nome` (valor `fernando_teste`, por `cliente.Request.AddHeader`); *Ping* chama `/ping`; *Hello* chama `/test`; *Error* acrescenta `/test` à base para provocar uma resposta 404.
3. Leia o `StatusCode` e o `ResponseText` do `TRALResponse` devolvido e mostre.
4. O `TRALResponse` é do chamador: libere com `Free`.

Não há autenticação: o servidor básico não pede senha.

## Como rodar

Rode antes o [Basic Server](../Basic%20Server) (porta 8000). Pacotes: `PascalRAL` e `IndyRAL`. Compile e execute `BasicClient.dproj`, depois clique nos botões. O servidor básico só tem a rota `/ping`: *Ping* mostra `pong` e os outros botões mostram a página 404.

Este exemplo só foi compilado (o formulário não foi aberto numa sessão com tela).

## O que aparece na tela

Uma janela com quatro botões (*Clientes*, *Ping*, *Hello*, *Error*); cada clique abre uma caixa de mensagem com a resposta ou o status.

## Depois

Guia: [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente). Versões: [FMX](../../FMX/Basic%20Client) e [Lazarus](../../../Lazarus/LCL/Basic%20Client).
