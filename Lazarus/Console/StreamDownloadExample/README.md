# StreamDownloadExample

Uma resposta grande (aqui, 1 MB) que o servidor manda em pedaços com `Send` e o cliente lê em pedaços com `OnReceiveData`: nenhum dos dois segura o corpo inteiro na memória. Use para downloads grandes, listas lidas do banco aos poucos ou qualquer resposta que você não quer montar inteira antes de enviar. Servidor e cliente rodam no mesmo programa porque o recurso só se vê com as duas pontas; o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Servidor:** a rota (marcada `Streaming := True`) escolhe o `ContentType` e o cabeçalho `X-Sha256` (o hash do que vai mandar) *antes* do primeiro `Send`, porque o primeiro `Send` já envia status e cabeçalhos; depois manda 16 pedaços de 64 KB, cada um com `AResponse.Send`. `Send` devolve `False` se o cliente foi embora.
2. **Cliente, o tratador:** `OnReceiveData` é o evento que recebe cada pedaço já descomprimido, isto é, depois de desfeita a compressão que o servidor tenha aplicado (`ABuffer`, `ASize`); o exemplo conta e alimenta um hash incremental (`HashUpdate`) e deixa o pedaço ir.
3. **Cliente, a chamada:** `Client.Get('download', Tratador, Resposta)` entrega os pedaços ao tratador em vez de guardar o corpo. Essa sobrecarga de `Get` (a que recebe o método do tratador) é a forma de dar o `OnReceiveData` ao cliente: o `Arrived` do exemplo é o tratador.
4. **Conferir:** o hash calculado durante a chegada deve ser igual ao do cabeçalho.

O motor (a biblioteca HTTP que o RAL usa) precisa enviar ao vivo (Indy, fpHTTP, Sagui, que é a biblioteca C libsagui, ou Synopse `smThreads`, o modo do mORMot2 com uma thread por conexão); o exemplo usa Indy no Delphi e fpHTTP no Lazarus, numa porta livre (`Port := 0`, `BoundPort`). O número de pedaços que o cliente vê depende da rede (aqui 278 leituras para 16 envios): conta o total de bytes.

## Como rodar

Pacotes: `PascalRAL` e `IndyRAL` (Delphi) ou `fphttpral` (Lazarus). Compile e execute.

## O que aparece na tela

```
status 200, 1048576 bytes in 278 pieces
sha256 sent:     734728bf8921a229a90fe9b0334d8ef99a76d07734e295e48b35de3f1f08b8b7
sha256 received: 734728bf8921a229a90fe9b0334d8ef99a76d07734e295e48b35de3f1f08b8b7
the download is intact
```

(Saída do Lazarus no Linux.)

## Depois

Guia: [Resposta em fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/resposta-em-fluxo). Para eventos em vez de bytes, o [SSEExample](../SSEExample).
