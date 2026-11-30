# GrpcExample

Um servidor **gRPC** com o PascalRAL 2.0. gRPC é um protocolo de chamadas remotas: o cliente chama um método do servidor como se fosse uma função, e as mensagens trafegam em *protobuf* (um formato binário compacto, descrito por um arquivo `.proto`). Use quando outro sistema, em qualquer linguagem, precisa chamar o seu por um contrato fechado e rápido. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. O serviço: `greeter.proto` descreve o serviço `Greeter` com uma chamada, `SayHello` (uma mensagem entra, uma sai; é a chamada *unária*). O `Greeter.pas` foi escrito pelo `ralprotoc` (`ralprotoc greeter.proto`, programa em `tools/ralprotoc` do PascalRAL; veja como compilá-lo no [ProtobufExample](../ProtobufExample)) e traz a classe base `TGreeterServiceBase`. `TGreeter` herda dela e escreve `SayHello`: recebe `THelloRequest` e devolve uma `THelloReply` nova.
2. `TRALGrpcModule.AddService` liga o serviço ao módulo, e `Module.Server` liga o módulo ao servidor. O módulo fala gRPC-Web (gRPC sobre HTTP/1.1) em qualquer motor.
3. `MaxMessageSize` limita o tamanho de uma mensagem (4 MB por padrão; aqui 1 MB). Uma mensagem maior é recusada, e o mesmo vale para o que uma mensagem compactada com gzip viraria depois de descompactada.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleProtobufPackage`, `RALModuleGrpcPackage` e o do motor (`fphttpral`). Compile e execute; ENTER encerra. Porta padrão 8000; `--port=8001` muda. Com o programa rodando, chame-o com o [GrpcClientExample](../GrpcClientExample).

## O que aparece na tela

```
gRPC server on port 8000: demo.greet.Greeter/SayHello
Press ENTER to stop
```

## Depois

Guia: [gRPC](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc). Próximos: [GrpcClientExample](../GrpcClientExample) (chamar este servidor) e [GrpcStreamingExample](../GrpcStreamingExample) (os três tipos de fluxo).
