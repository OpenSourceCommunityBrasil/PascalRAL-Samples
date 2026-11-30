# SOAPAction (LCL)

Cliente SOAP montado no designer: o `TRALSOAPClient` (o cliente do protocolo SOAP, que troca envelopes XML), a operação e o botão são ligados no formulário, sem código além do evento que mostra a resposta. Use quando uma tela precisa chamar um serviço SOAP com poucos cliques.

## Passo a passo

1. `TRALSOAPClient`: `BaseURL` (`http://127.0.0.1:8000`), `ServicePath` (`/calc`) e `Namespace` (`urn:calc`) dizem onde está o serviço. `EngineType = 'fpHTTP'` escolhe o motor HTTP do cliente. `Operations` tem a operação `Somar` com os parâmetros `a` e `b` e o resultado `SomarResult`.
2. `Security` é o login WS-Security (a segurança embutida no envelope SOAP): usuário `alice`, senha `s3cret`, tipo `wptDigest` (a senha não vai pura, vai um resumo dela). Esse usuário e essa senha **não são seus**: são os do serviço de exemplo [WSSecurityExample](../../../Delphi/Console/WSSecurityExample), que está no `.dfm`/`.lfm` só porque o exemplo precisa de um login que funcione.
3. `TRALSOAPExecute` (uma ação): `Client` aponta para o cliente e `Operation` nomeia a operação; o `Action` do botão é essa ação.
4. `OnSOAPResponse`: `Client1SOAPResponse` escreve o resultado no memo.

## Como rodar

Rode o [WSSecurityExample](../../../Delphi/Console/WSSecurityExample) antes: ele é o serviço em `127.0.0.1:8000` (`Somar`, `urn:calc`, `/calc`). Pacotes: `PascalRAL`, `RALModuleXMLPackage`, `RALModuleSOAPPackage` e o motor `fphttpral`. Compile, execute e clique em Somar.

Este exemplo só foi compilado. Os valores de `a` e `b` (2 e 3) estão na operação do formulário; com o serviço no ar a linha seria `Somar = 5`.

## O que aparece na tela

Uma janela com o botão e um memo; cada clique acrescenta uma linha `Somar = <resultado>` (por esses valores, 5).

## Depois

Guia: [Cliente SOAP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-soap). Versão em Delphi: [SOAPAction](../../../Delphi/VCL/SOAPAction).
