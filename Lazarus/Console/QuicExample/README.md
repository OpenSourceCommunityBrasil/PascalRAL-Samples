# QuicExample

**QUIC** é um transporte mais novo que o TCP, bom para redes ruins e para celular: um pacote perdido atrasa só o pedido dele, e a conexão sobrevive à troca de Wi-Fi para 4G. No RAL ele liga **um programa RAL a outro programa RAL**. Não é HTTP/3: o RAL põe o seu próprio formato (um *frame*) nos fluxos do QUIC, então navegador, `curl` e nginx não entendem; as duas pontas precisam ser RAL. Use entre um aplicativo e o servidor de vocês, quando o TCP incomoda. O exemplo roda as duas pontas no mesmo programa. O básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. As unidades do motor são `MsQuic` (a ligação com a biblioteca nativa), `RALMsQuicServer` e `RALMsQuicClient` (pacote `MsQuicRAL` no Delphi, `msquicral` no Lazarus).
2. O MsQuic é uma biblioteca nativa da Microsoft, que **não vem** com o RAL: `msquic.dll` (Windows, ao lado do programa) ou `libmsquic.so.2` (Linux), na versão **OpenSSL**. O exemplo carrega a biblioteca primeiro; se ela falta, diz o que falta e sai com código 0. `RAL_MSQUIC_LIB` aponta o arquivo quando ele está em outro lugar.
3. O servidor é um `TRALMsQuicServer` com `Port` (UDP, não TCP) e rotas como em qualquer servidor. O QUIC não tem modo sem criptografia, então precisa de certificado; aqui o plugin `TRALSelfSignedPlugin` cria um ao iniciar (veja o [SelfSignedExample](../SelfSignedExample)).
4. O cliente é o `TRALClient` comum com `EngineType := ENGINEMSQUIC`. Como o certificado é autoassinado, o cliente confia no **fingerprint** dele (`SSL.Pins`), sem autoridade certificadora.

## Como rodar

Pacotes: `PascalRAL`, `MsQuicRAL` e `RALPluginTLSPackage` (que traz `RALPluginSSLPackage` e `RALNetPackage`; no Lazarus: `PascalRAL`, `msquicral` e `RALPluginTLSPackage`). As bibliotecas testadas estão no branch `external` do repositório, na pasta `msquic`. Compile e execute:

```
RAL_MSQUIC_LIB=/caminho/libmsquic.so.2 ./ralQuicExample
```

No Windows (PowerShell), com a `msquic.dll` ao lado do `.exe` não precisa de variável; senão:

```
$env:RAL_MSQUIC_LIB = "C:\caminho\msquic.dll"; .\RALQuicExample.exe
```

## O que aparece na tela

Sem a biblioteca (o Linux mostra a mensagem do sistema na língua dele):

```
MsQuic library not found: could not load "libmsquic.so.2": libmsquic.so.2: cannot open shared object file: No such file or directory
Put msquic.dll (or libmsquic.so.2) beside the program, or set RAL_MSQUIC_LIB.
```

Com a biblioteca (testado com `libmsquic.so.2` 2.6.3 no Linux; a `msquic.dll` do Windows não foi rodada aqui):

```
QUIC server on UDP port 8100
client got 200 pong over QUIC
```

## Depois

Guia: [QUIC](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/quic) e o manual do motor em `src/engine/msquic/README.md`. Exemplos vizinhos: [SelfSignedExample](../SelfSignedExample) e [Http2Example](../Http2Example).
