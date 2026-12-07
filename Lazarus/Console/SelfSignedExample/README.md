# SelfSignedExample

**HTTPS sem certificado comprado nem `openssl` na mão**: o `TRALSelfSignedPlugin` cria um certificado autoassinado (assinado por ele mesmo, sem uma autoridade conhecida; em Pascal puro) quando o servidor sobe, liga o HTTPS e renova antes de vencer (`RenewBeforeDays`, 30 dias por padrão). O cliente não confia num certificado que ninguém garante; ele confia na **impressão digital** (o hash do certificado) que recebeu, e a fixa (`SSL.Pins`, em inglês "pin"). Use em rede interna, equipamentos e testes.

Servidor e cliente rodam no mesmo programa (motor fpHTTP, a biblioteca HTTP) porque as duas pontas formam um só esquema. Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. `TRALSelfSignedPlugin` com `Server := ...` e a pasta dos arquivos (`Folder`): ao ativar o servidor ele cria o certificado, se não houver um bom na pasta, e liga o HTTPS na porta 8443.
2. Um cliente que fixa (`SSL.Pins`) outra impressão digital recusa o servidor.
3. Um cliente que fixa a impressão do plugin (`Plugin.Fingerprint`) aceita, sem CA nenhuma.

## Como rodar

Pacotes: `fphttpral`, `PascalRAL` e `RALPluginTLSPackage` (que traz `RALPluginSSLPackage` e `RALNetPackage`, o TLS do RAL, que serve o https em qualquer motor). O motor precisa das bibliotecas OpenSSL para servir e chamar https (no Linux, as do sistema; no Windows, as DLLs da pasta `external`). Compile e execute.

## O que aparece na tela

```
Certificate fingerprint: 087D05D55AB864F473D230A9886458C6437D91A65245DF2F68277729489934DF
wrong pin: refused (Connect to localhost:8443 failed: )
right pin: 200 hello over https
```

O programa usa sempre a pasta `ralselfsigned` dentro da pasta temporária do sistema e não a apaga. Na primeira execução o certificado é criado; nas seguintes o plugin reaproveita o que está lá e a impressão é a mesma, até faltar menos de 30 dias para vencer. Para ver uma impressão nova, apague essa pasta.

## Depois

Guias: [Certificado automático](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/certificado-automatico), [HTTPS no cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/https-cliente-ral) e [HTTPS no motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/https-interno).
