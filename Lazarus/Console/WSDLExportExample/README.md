# WSDLExportExample

O WSDL (o arquivo XML que descreve um serviço SOAP) gravado em disco. É o contrato que quem escreve o cliente, em qualquer linguagem, pede: operações, tipos dos parâmetros, as ligações SOAP 1.1 e 1.2 (as duas versões do protocolo, cada uma com seu `binding`) e o endereço. O servidor também responde o WSDL em `GET <Domain>?wsdl`, mas o arquivo serve para entregar o contrato sem o serviço no ar.

## Passo a passo

1. Um `TRALSOAPModule` (`Domain`, `Namespace`, `ServiceName`) com uma operação, `Add`, e dois parâmetros de entrada inteiros e obrigatórios: é deles que o WSDL é gerado. Ninguém escuta em porta nenhuma.
2. `TRALWSDLExporter.SaveToFile(Module, 'http://localhost:8000/calc', 'calc.wsdl')` grava o arquivo; o segundo parâmetro é o endereço (`location`) onde o serviço vai estar.
3. O programa lê o arquivo de volta como XML (`TRALXMLDocument.LoadFromFile`) e consulta a raiz, a operação do `portType` (a lista de operações do serviço, sem dizer como trafegam) e o endereço. No arquivo os elementos têm o prefixo `wsdl:` (`<wsdl:definitions>`), mas os caminhos XPath do programa (`/definitions/@name`, `//portType/operation`) casam pelo nome local, sem o prefixo; por isso a consulta acha o que procura.

## Como rodar

O arquivo `calc.wsdl` sai na pasta atual. Pacotes: `PascalRAL`, o motor `InProcRAL` (`inprocral` no Lazarus; um motor que não abre rede), `RALModuleXMLPackage` e `RALModuleSOAPPackage`. Compile e execute.

## O que aparece na tela

```
calc.wsdl: wsdl:definitions of service Calc
1 operation(s) in the port type; first: Add
address: http://localhost:8000/calc
```

## Depois

Guia: [Módulo SOAP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/modulo-soap). O cliente que usa o contrato: [SOAPAction](../../../Delphi/VCL/SOAPAction) (formulário) e [WSSecurityExample](../WSSecurityExample).
