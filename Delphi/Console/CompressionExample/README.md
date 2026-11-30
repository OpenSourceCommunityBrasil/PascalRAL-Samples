# CompressionExample

O cliente pede, em `Accept-Encoding`, um de quatro formatos de compressão (gzip, deflate, Brotli ou Zstandard) e o servidor responde nele. Use quando respostas de texto grandes (JSON, listas) pesam na rede: o servidor só liga o `TRALCompressPlugin` e cada cliente escolhe o que lê. O servidor roda na memória (motor InProc: liga cliente e servidor no mesmo processo, sem porta); o básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. O servidor liga o `TRALCompressPlugin` e nada mais: com `CompressType = ctNone` ele segue o que o cliente pede, limitado ao que está registrado (cada formato se registra quando a sua unit entra no programa).
2. Brotli e Zstandard carregam bibliotecas externas: o programa confere `TBrotli.IsLoaded` e `ZSTDIsLoaded` e diz qual falta, seguindo com gzip e deflate.
3. O cliente pede um formato com `Client.AcceptEncoding := 'gzip'` (ou `deflate`, `br`, `zstd`); o servidor conta, num `AddFinishHandler`, os bytes que foram para o fio (`BytesSent`) e o cliente entrega o corpo já descompactado.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL` (`inprocral` no Lazarus), `RALCompressBrotliPackage` e `RALCompressZStdPackage`. Os dois últimos precisam dos submódulos do git em `src/others` (repositórios de terceiros que ficam dentro do RAL e vêm vazios até você rodar `git submodule update --init --recursive` na raiz do RAL: `pascal_brotli` e `ZSTD`) e das bibliotecas, que estão na branch `external` (pasta `PascalRAL-external`: `brotli` e `zstandard`):

- Delphi Win32: o Brotli vai ligado no executável; só falta `libzstd.dll` ao lado do `.exe`.
- Delphi Win64: `brotlicommon.dll`, `brotlienc.dll`, `brotlidec.dll` e `libzstd.dll` ao lado do `.exe`.
- Lazarus no Linux: `brotlicommon.so`, `brotlienc.so`, `brotlidec.so` (o programa procura exatamente esses nomes; a distribuição traz `libbrotli*.so.1`; crie links com o nome certo, por exemplo `sudo ln -s /usr/lib/x86_64-linux-gnu/libbrotlicommon.so.1 /usr/lib/x86_64-linux-gnu/brotlicommon.so`, e o mesmo para `enc` e `dec`) e `libzstd.so`.

Sem uma delas o programa diz qual falta e segue com as outras.

## O que aparece na tela

Com as quatro bibliotecas:

```
gzip     status 200, Content-Encoding "gzip", 1079 bytes on the wire, 21092 after reading
deflate  status 200, Content-Encoding "deflate", 1061 bytes on the wire, 21092 after reading
br       status 200, Content-Encoding "br", 538 bytes on the wire, 21092 after reading
zstd     status 200, Content-Encoding "zstd", 534 bytes on the wire, 21092 after reading
```

Sem o Brotli, esta mensagem aparece antes das linhas e a linha `br` não sai:

```
Library not found: brotli (see the README); going on with the others
```

## Depois

Guia: [Desempenho](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/desempenho) (compressão) e [Resposta em fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/resposta-em-fluxo) (compressão de respostas em pedaços). O [StreamDownloadExample](../StreamDownloadExample) mostra a resposta em pedaços.
