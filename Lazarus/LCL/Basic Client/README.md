# Basic Client (Lazarus)

Porte para Lazarus do `Delphi/VCL/Basic Client`: um formulário com um `TRALClient` e um `TRALClientBasicAuth` que chama um servidor RAL por botões. Use como ponto de partida de um cliente gráfico; o motor é o `fpHTTP`, que vem com o FPC.

## Passo a passo

1. No formulário (`principal.lfm`): `cliente` (`TRALClient`, `EngineType = 'fpHTTP'`) e `basic` (`TRALClientBasicAuth`, usuário `admin`, senha `admin`) ligados por `Authentication = basic`.
2. Cada botão aponta `cliente.BaseURL.Text` para o servidor e faz um `Get` (`/clientes`, `/ping`, `/test`). O botão *Error* acrescenta `/test` à base para provocar uma resposta 404.
3. O `TRALResponse` devolvido é do chamador: o código mostra `ResponseText` (ou o status, se não for 200) e o libera com `Free`.

## Como rodar

Rode antes o `Lazarus/LCL/Basic Server` (porta 8000). Pacotes: `PascalRAL`, `fphttpral` e `ralpluginauthpackage`. Compile e execute, depois clique nos botões. O servidor básico só tem a rota `/ping`: *Ping* mostra a resposta e os outros botões mostram a página 404.

Este exemplo só foi compilado (o formulário não foi aberto numa sessão com tela).

## O que aparece na tela

Uma janela com quatro botões (*Clientes*, *Ping*, *Hello*, *Error*); cada clique abre uma caixa de mensagem com a resposta ou o status.

## Depois

Guia: [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente). Versão em Delphi: `Delphi/VCL/Basic Client`.
