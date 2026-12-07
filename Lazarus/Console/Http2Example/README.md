# Http2Example

**HTTP/2** manda vários pedidos pela mesma conexão e permite respostas em pedaços. O PascalRAL não implementa o protocolo: quem fala HTTP/2 é a biblioteca **nghttp2**, que o motor `NgHttp2` carrega em tempo de execução. Servidor e cliente rodam no mesmo programa (as duas pontas do mesmo recurso), que sai ao terminar. Use este exemplo para ver o HTTP/2 funcionando e como confirmar o protocolo negociado. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O servidor é o `TRALNgHttp2Server` (só HTTP/2), na porta 8000, com as rotas `hello` e `stream`; as rotas são as de qualquer motor.
2. `stream` responde em pedaços: `BeginStream` fixa o status e cada `Send` é um pedaço (3, com 100 ms entre eles). `Send` devolve `False` se o cliente foi embora.
3. O cliente também é NgHttp2 (`EngineType := 'NgHttp2'`). Com `http://` a conexão é **h2c**, HTTP/2 sem TLS.
4. `ProtocolVersion` da resposta diz o que foi negociado: `rhv2` é HTTP/2.
5. Um `Get` com um procedimento (`Piece`) lê a resposta pedaço a pedaço, conforme chega.

Para HTTP/2 com TLS (**h2**), ligue um `TRALSSLPlugin` (`CertFile`, `KeyFile`) ao servidor antes de ativá-lo; o `SSL` do motor não é lido (comentário no fonte) e chame uma URL `https://`.

## Como rodar

A biblioteca nghttp2 (1.59 ou mais nova) precisa ser achada ao rodar: `libnghttp2.so.14` no Linux, `libnghttp2-14.dll` no Windows. Pacotes: `PascalRAL` e `NgHttp2RAL`. Compile `RALHttp2Example.dpr` (Delphi) ou `ralHttp2Example.lpi` (Lazarus) e execute.

## O que aparece na tela

```
RALServer (nghttp2) running on Port 8000
GET /hello -> 200 "Hello over HTTP/2.0" via HTTP/2
GET /stream (pieces arrive as the server sends them):
  got: piece 1 (14.758)
  got: piece 2 (14.858)
  got: piece 3 (14.958)
  status 200 via HTTP/2
```

Os números entre parênteses são os segundos e milissegundos de chegada: os pedaços chegam 100 ms um do outro, não todos no fim.

## Depois

Guia: [HTTP/2](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/http2). Vizinhos: [SelfSignedExample](../SelfSignedExample) e [HttpsRedirectExample](../HttpsRedirectExample) (HTTPS).
