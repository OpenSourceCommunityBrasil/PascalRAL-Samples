# XSocketExample

O motor **XSocket** (pacote `XSocketRAL`) serve e chama HTTP sobre a biblioteca Delphi-Cross-Socket, que usa IOCP no Windows e epoll no Linux (os mecanismos do sistema para atender muitas conexões com poucas threads). Use quando quiser esse tipo de servidor assíncrono. Só Delphi 11 ou mais novo. Servidor e cliente rodam no mesmo programa, que sai ao terminar. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O servidor é o `TRALXSocketServer`, na porta 8000, com as rotas `hello` e `stream`; as rotas são as de qualquer motor.
2. `stream` responde em pedaços: `BeginStream` fixa o status e cada `Send` é um pedaço (3, com 100 ms entre eles).
3. O cliente também é XSocket (`EngineType := 'XSocket'`) e chama `/hello`.
4. O cliente XSocket entrega o corpo inteiro no fim e não faz fluxo; por isso `/stream` é lido com o cliente `Indy`, que entrega os pedaços conforme chegam.

Para HTTPS, ligue um `TRALSSLPlugin` (`CertFile`, `KeyFile`, PEM, chave sem senha) ao servidor antes de ativá-lo; o `SSL` do motor não é lido (comentário no fonte) e chame uma URL `https://`; o OpenSSL 3 precisa ser achado ao rodar. O cliente XSocket não confere o certificado do servidor.

## Como rodar

A biblioteca [Delphi-Cross-Socket](https://github.com/winddriver/Delphi-Cross-Socket) precisa estar no caminho de bibliotecas do Delphi (pastas `Net`, `Utils` e `DelphiToFPC`). Pacotes: `PascalRAL`, `XSocketRAL` e `IndyRAL`. Compile `RALXSocketExample.dpr` e execute.

## O que aparece na tela

```
RALServer (XSocket) running on Port 8000
GET /hello -> 200 "Hello from XSocket"
GET /stream (pieces arrive as the server sends them):
  got: piece 1 (...)
  got: piece 2 (...)
  got: piece 3 (...)
  status 200
```

Os números entre parênteses são os segundos e milissegundos de chegada de cada pedaço (100 ms de intervalo). Esta saída é pelo formato do fonte: o exemplo não foi executado aqui (a biblioteca não está instalada nesta máquina).

## Depois

Guia: [Motor XSocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-xsocket). Vizinho: [Http2Example](../Http2Example).
