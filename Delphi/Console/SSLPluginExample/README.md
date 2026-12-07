# SSLPluginExample

**Um plugin de TLS para qualquer motor**: o `TRALSSLPlugin` guarda o certificado e a chave (arquivos PEM, `CertFile` e `KeyFile`, ou o texto, `CertPEM` e `KeyPEM`) e o servidor serve https com eles, seja qual for o motor (fpHTTP, Indy, NgHttp2, mORMot2...). O plugin manda: enquanto estiver ligado ao servidor, as propriedades de SSL do próprio motor são ignoradas; com `Enabled := False` o servidor volta ao http puro.

Aqui o certificado vem do `TRALSelfSignedPlugin` usado como gerador (sem servidor ligado); em produção `CertFile` e `KeyFile` apontam para os seus arquivos. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication); o certificado automático está no [SelfSignedExample](../SelfSignedExample).

## Passo a passo

1. O gerador cria (ou reaproveita) o certificado e a chave na pasta `ralsslplugin` da pasta temporária.
2. O `TRALSSLPlugin` recebe os dois arquivos e `Server := ...`: ao ativar o servidor ele liga o https na porta 8443.
3. O cliente fixa a impressão digital do certificado (`SSL.Pins`) e chama `https://localhost:8443`.
4. Com `TLS.Enabled := False` o mesmo servidor atende só http.

## Como rodar

Pacotes: `Indy (RALIndyServer)`, `PascalRAL`, `RALPluginSSLPackage` e `RALPluginTLSPackage`. O motor precisa das bibliotecas OpenSSL (no Linux, as do sistema; no Windows, as DLLs da pasta `external`). Compile e execute.

## O que aparece na tela

```
https: 200 hello over https
http: 200 hello over https
```

## Depois

Guia: [Plugin de TLS](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/plugin-tls).
