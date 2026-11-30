# ProtobufExample

Protocol Buffers (protobuf) com o PascalRAL: um formato binário compacto, definido por um arquivo `.proto` que descreve as mensagens. A ferramenta `tools/ralprotoc` (no repositório do PascalRAL) escreve uma unit Pascal com uma classe por mensagem, e a classe codifica e decodifica o formato binário e o JSON do proto3 (a versão atual da linguagem do `.proto`). Use para trocar dados compactos com serviços que já falam protobuf (ou gRPC, o protocolo de chamadas remotas que usa protobuf nas mensagens).

## Passo a passo

1. `shop.proto` descreve um enum (`Status`) e duas mensagens (`Item`, `Order`). A unit `Shop.pas` foi gerada por `ralprotoc -out=. shop.proto` e fica guardada aqui; gere de novo quando mudar o `.proto`. O `ralprotoc` é um programa de console que você compila uma vez, a partir de `tools/ralprotoc/ralprotoc.dpr`: no Delphi, abra-o na IDE (com a pasta `src` do RAL no Library Path) e compile; no Lazarus/FPC, `fpc -Fu<cada pasta de src do RAL, menos engine, others e design> -Fi<src/core> ralprotoc.dpr`.
2. Preencha a mensagem pelas propriedades; `repeated` (um campo que se repete, uma lista) de mensagens é uma lista com `Add`.
3. `Order.Encode` devolve os bytes; `Decoded.Decode(Bytes)` lê de volta noutra mensagem.
4. `Order.ToJSON` escreve o JSON canônico do proto3 (`int64` como texto, enum pelo nome).

## Como rodar

Pacotes: `PascalRAL` e `RALModuleProtobufPackage`. Compile e execute.

## O que aparece na tela

```
29 bytes: 08E9071203416E61180222110A04436166651002190000000000002940
decoded: Ana ordered 2 x Cafe, status STATUS_SHIPPED
{"id":"1001","customer":"Ana","status":"STATUS_SHIPPED","items":[{"product":"Cafe","qty":2,"price":12.5}]}
```

Os 29 bytes valem para esta mensagem; com outros dados o tamanho muda.

## Depois

Guia: [Protocol Buffers](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/protobuf). Serviços sobre as mensagens: [GrpcExample](../GrpcExample).
