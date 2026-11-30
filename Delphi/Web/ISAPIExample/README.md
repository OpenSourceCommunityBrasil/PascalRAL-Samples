# RALISAPIExample

Uma extensão **ISAPI** é uma DLL que o **IIS** (o servidor web da Microsoft) carrega uma vez e chama a cada pedido. Com o `TRALWebBrokerServer` (WebBroker é o framework web do Delphi, que serve de ponte para o IIS), o servidor do RAL fica ativo enquanto a DLL estiver carregada (os plugins guardam estado entre pedidos) e cada pedido passa pelo `TRALWebBrokerModule`. Use para hospedar a API no IIS. Só Delphi, Windows. O básico de um servidor está em [ConsoleApplication](../../Console/ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. A classe de módulo web do WebBroker é a do RAL (`TRALWebBrokerModule`): todo pedido do IIS passa por ela.
2. Um `TRALWebBrokerServer` por biblioteca, ativo do carregamento até a descarga.
3. As rotas são as de qualquer motor: `/ping` responde `pong`; `/echo?x=1` devolve `x` e o corpo, e o cabeçalho `X-Test` volta em `X-Reply`.
4. `Active := True` e `Application.Run` devolve o controle ao IIS.

## Como rodar

Pacotes: `PascalRAL` e `WebBrokerRAL`. Compile a DLL `RALISAPIExample.dpr`. No IIS: em *ISAPI and CGI Restrictions* libere a DLL, crie um *Handler Mapping* do tipo `ISAPI-dll` que a execute e abra `http://localhost/ral/RALISAPIExample.dll/ping`.

## O que aparece na tela

Não rodou aqui (precisa do IIS). Pelo fonte, `/ping` responde `pong` (texto) e `/echo?x=1` com o corpo `ola` responde `1 ola`, com o cabeçalho `X-Reply: r-<valor de X-Test>`.

O mesmo servidor vira módulo do Apache 2.4 trocando `Web.Win.ISAPIApp` por `Web.ApacheApp` + `Web.HTTPD24Impl`.

## Depois

Guia: [IIS e Apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache). Vizinho: [ApacheExample](../../../Lazarus/Web/ApacheExample) (o módulo do Apache, em Lazarus).
