# GrpcClientExample

O cliente **gRPC** do PascalRAL 2.0: o `TGreeterClient`, escrito pelo `ralprotoc` a partir do `greeter.proto`, chama um servidor gRPC por um `TRALClient`. Use para consumir um serviço gRPC (do PascalRAL ou de qualquer outro) sem escrever o formato das mensagens à mão.

## Passo a passo

1. O transporte é um `TRALClient` (qualquer motor de cliente), com o endereço do servidor em `BaseURL`. Ele vem de `RAL_GRPC_HOST` e `RAL_GRPC_PORT` (padrão `127.0.0.1:8000`, o do [GrpcExample](../GrpcExample)).
2. O cliente gerado envia as chamadas por esse transporte: `Stub.Client := Http`. `Protocol := gpWeb` escolhe o gRPC-Web, que funciona em qualquer motor.
3. `SayHello(Request)` manda a mensagem e devolve a resposta (quem chama libera). Se o servidor não responde, o programa diz o que fazer e termina com código 0.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleProtobufPackage`, `RALModuleGrpcPackage` e o do motor (`fphttpral`). **Rode o GrpcExample antes.** Se o servidor estiver em outra máquina ou porta:

```
export RAL_GRPC_HOST=192.168.0.10 RAL_GRPC_PORT=8001
```

No Windows (`cmd`): `set RAL_GRPC_HOST=192.168.0.10` e `set RAL_GRPC_PORT=8001`.

## O que aparece na tela

Com o GrpcExample rodando:

```
SayHello(Ana) = Hello Ana
```

Sem ele:

```
No answer from http://127.0.0.1:8000: gRPC UNAVAILABLE: Connect to 127.0.0.1:8000 failed:
Run GrpcExample first.
```

## Depois

Guia: [gRPC](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc). Próximo: [GrpcStreamingExample](../GrpcStreamingExample) (fluxos de mensagens).
