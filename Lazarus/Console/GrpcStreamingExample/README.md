# GrpcStreamingExample

Os três tipos de **fluxo** do gRPC (uma chamada que troca várias mensagens em vez de uma): do servidor para o cliente, do cliente para o servidor e nos dois sentidos. Servidor e cliente rodam no mesmo programa, para você ver as duas pontas de cada fluxo. A chamada simples (uma mensagem, uma resposta) e o básico de um servidor estão no [GrpcExample](../GrpcExample).

## Passo a passo

`counter.proto` descreve o serviço `Counter` com um método de cada tipo; o `Counter.pas` foi escrito pelo `ralprotoc` (`ralprotoc counter.proto`; veja o [ProtobufExample](../ProtobufExample)).

1. **Fluxo do servidor** (`Count`): uma requisição, várias respostas. O serviço chama `ACall.Send` para cada uma (devolve `False` quando o cliente foi embora); o cliente recebe cada resposta num manipulador, assim que chega.
2. **Fluxo do cliente** (`Sum`): várias requisições, uma resposta. O serviço lê com `ACall.Receive` (devolve `nil` depois da última) e devolve a soma; o cliente passa uma lista de mensagens (`TNumberList`).
3. **Fluxo nos dois sentidos** (`Double`): várias requisições, uma resposta para cada. O serviço lê com `Receive` e responde com `Send`. Neste servidor as respostas só saem depois que o cliente mandou tudo (o gRPC-Web é *half duplex*: cada ponta fala por vez).

## Como rodar

Pacotes: `PascalRAL`, `RALModuleProtobufPackage`, `RALModuleGrpcPackage` e o do motor (`fphttpral`). Compile e execute; o programa usa a porta 8000 e sai ao terminar.

## O que aparece na tela

```
Count(5): 1 2 3 4 5
Sum(10, 20, 30, 40) = 100 of 4 numbers
Double(10, 20, 30, 40): 20 40 60 80
```

## Depois

Guia: [gRPC](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc). Antes: [GrpcExample](../GrpcExample) e [GrpcClientExample](../GrpcClientExample).
