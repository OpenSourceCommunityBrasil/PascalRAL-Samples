# WSDLExportExample

O WSDL de um servico SOAP gravado em arquivo. E o contrato que quem escreve o cliente
(em qualquer linguagem) pede: operacoes, tipos dos parametros, as ligacoes SOAP 1.1 e 1.2 e
o endereco. O servidor tambem responde o WSDL em `GET <Domain>?wsdl`, mas o arquivo serve
para entregar o contrato sem o servico no ar.

## Passo a passo

1. Um `TRALSOAPModule` (`Domain`, `Namespace`, `ServiceName`) com uma operacao, `Add`, e dois
   parametros de entrada inteiros e obrigatorios: e deles que o WSDL e gerado. Ninguem escuta
   em porta nenhuma.
2. `TRALWSDLExporter.SaveToFile(Module, 'http://localhost:8000/calc', 'calc.wsdl')` grava o
   arquivo; o segundo parametro e o endereco onde o servico vai estar.
3. O programa le o arquivo de volta como XML (`TRALXMLDocument.LoadFromFile`) e consulta
   a raiz, a operacao do `portType` e o endereco do servico.

## Como rodar

O arquivo `calc.wsdl` sai na pasta atual. Pacotes: `PascalRAL`, o motor `InProcRAL`
(`inprocral` no Lazarus), `RALModuleXMLPackage` e `RALModuleSOAPPackage`. Compile e execute.

## O que aparece na tela

```
calc.wsdl: wsdl:definitions of service Calc
1 operation(s) in the port type; first: Add
address: http://localhost:8000/calc
```

## Depois

Guia: [Modulo SOAP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/modulo-soap).
O cliente que usa o contrato: `SOAPAction` (formulario) e `WSSecurityExample`.
