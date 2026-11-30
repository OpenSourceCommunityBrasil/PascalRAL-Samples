# Basic Client (FMX)

Um cliente RAL dentro de um formulário FireMonkey: um `TRALClient` (o componente que chama a API), um campo com o endereço, um botão *Get* e um memo com o resultado. Use como ponto de partida de um cliente gráfico multiplataforma; o motor é o Indy.

## Passo a passo

Os mesmos passos estão numerados no fonte (`Unit1.pas`):

1. No formulário (`Unit1.fmx`): `RALClient1` (`TRALClient`, `EngineType = 'Indy'`). O endereço completo a chamar fica no campo `Edit1` (`http://localhost:8000/ping`).
2. O botão chama `RALClient1.Get(Edit1.Text, AResp)`.
3. Leia o `StatusCode` e o `ResponseText` do `TRALResponse` devolvido e mostre no memo.
4. O `TRALResponse` é do chamador: libere com `Free`.

Não há autenticação: o servidor básico não pede senha.

## Como rodar

Rode antes o [Basic Server](../Basic%20Server) (porta 8000). Pacotes: `PascalRAL` e `IndyRAL`. Compile e execute `BasicClient.dproj` e clique em *Get*. Só foi compilado (o formulário não foi aberto numa sessão com tela).

## O que aparece na tela

No memo, `StatusCode: 200` e, na linha seguinte, `pong`. Trocando o endereço para uma rota que o servidor não tem, o status é 404 e o texto, a página de erro.

## Depois

Guia: [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente). Versões: [VCL](../../VCL/Basic%20Client) e [Lazarus](../../../Lazarus/LCL/Basic%20Client).
