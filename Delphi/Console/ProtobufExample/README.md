# ProtobufExample

Protocol Buffers com o PascalRAL: voce descreve as mensagens num `.proto`, a ferramenta
`tools/ralprotoc` escreve uma unit Pascal com uma classe por mensagem, e a classe codifica e
decodifica o formato binario e o JSON do proto3. Use para trocar dados compactos com
servicos que ja falam protobuf (ou gRPC).

## Passo a passo

1. `shop.proto` descreve um enum (`Status`) e duas mensagens (`Item`, `Order`). A unit
   `Shop.pas` foi gerada por `ralprotoc -out=. shop.proto` e fica guardada aqui; gere de novo
   quando mudar o `.proto` (compile o `tools/ralprotoc/ralprotoc.dpr` uma vez).
2. Preencha a mensagem pelas propriedades; `repeated` de mensagens e uma lista com `Add`.
3. `Order.Encode` devolve os bytes; `Decoded.Decode(Bytes)` le de volta noutra mensagem.
4. `Order.ToJSON` escreve o JSON canonico do proto3 (`int64` como texto, enum pelo nome).

## Como rodar

Pacote: `PascalRAL` e `RALModuleProtobufPackage`. Compile e execute.

## O que aparece na tela

```
29 bytes: 08E9071203416E61180222110A04436166651002190000000000002940
decoded: Ana ordered 2 x Cafe, status STATUS_SHIPPED
{"id":"1001","customer":"Ana","status":"STATUS_SHIPPED","items":[{"product":"Cafe","qty":2,"price":12.5}]}
```

## Depois

Guia: [Protocol Buffers](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/protobuf).
Servicos sobre as mensagens: `GrpcExample`.
