# SSLClientPluginExample

**Um plugin de TLS para o cliente, de qualquer motor**: o `TRALSSLClientPlugin` guarda as autoridades em que o cliente confia (`CAFile`, e `UseSystemCAs` para as do sistema) e, se o servidor pedir, o certificado do próprio cliente (`CertFile` e `KeyFile`). Enquanto estiver ligado ao cliente, as propriedades de SSL do próprio motor são ignoradas, seja qual for o motor (fpHTTP, Indy, NgHttp2, mORMot2...). Os motores que não deixam o RAL tocar no TLS (netHTTP, OkHttp, Kwik, MsQuic) recusam o plugin antes de abrir a conexão.

Aqui o certificado do servidor é autoassinado, então ele mesmo é a autoridade que o cliente aceita. Com um servidor de verdade, `CAFile` é o arquivo da autoridade que assinou o certificado dele. O lado do servidor está no [SSLPluginExample](../SSLPluginExample); os fundamentos de um cliente, no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. Um servidor sobe https na porta 8443 com um certificado autoassinado; outro certificado, de um desconhecido, também é gerado.
2. O cliente recebe um `TRALSSLClientPlugin` cujo `CAFile` é o certificado do servidor: a chamada passa.
3. Outro cliente recebe o certificado do desconhecido como autoridade: a chamada é recusada.

## Como rodar

Pacotes: `Indy (RALIndyServer)`, `PascalRAL`, `RALPluginSSLPackage` e `RALPluginTLSPackage`. O motor precisa das bibliotecas OpenSSL (no Linux, as do sistema; no Windows, as DLLs da pasta `external`). Compile e execute.

## O que aparece na tela

```
trusted authority: 200 hello over https
other authority: refused
```

## Depois

Guia: [Plugin de TLS](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/plugin-tls).
