# UploadScanExample

Um arquivo enviado pelo usuário pode trazer um vírus. O `TRALUploadScanPlugin` (pacote `RALModuleWebPackage`) entrega cada arquivo de um upload a um *scanner* antes de qualquer rota rodar, e o `TRALClamAVScanner` pergunta a um daemon do ClamAV (o `clamd`, o antivírus de código aberto) por TCP. Nada do arquivo é gravado pelo plugin: um arquivo infectado recebe 422 e a sua rota nem é chamada. Use em qualquer rota que aceite arquivos de gente em quem você não confia.

## Passo a passo

1. O scanner: `TRALClamAVScanner.Host` e `Port` apontam o `clamd` (o programa lê `RAL_CLAMAV_HOST` e `RAL_CLAMAV_PORT`, padrão 3310) e `Ping` confere se ele responde.
2. O plugin: `Scan.Server`, `Scan.Scanner` e `ScanFailAction`. Com `sfaReject` (padrão) um arquivo que não pôde ser examinado (clamd parado) recebe 503 com `Retry-After`; com `sfaAccept` ele passa. O servidor mínimo está no [ConsoleApplication](../ConsoleApplication); aqui ele roda na memória (InProc) e o cliente é a sonda.
3. A rota `/upload` só responde o nome do arquivo recebido: quando ela roda, o arquivo já foi aprovado.
4. A sonda envia um texto comum (200) e o arquivo de teste EICAR (422). A EICAR é uma cadeia de texto padrão, publicada em eicar.org, que todo antivírus reconhece e que não faz mal nenhum.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebPackage` e o motor `InProcRAL` (`inprocral` no Lazarus).

Suba um `clamd` com `TCPSocket 3310` e `TCPAddr 127.0.0.1` no `clamd.conf` (como em `sudo apt install clamav-daemon`; não exponha a porta fora da máquina) e diga onde ele está. Sem `RAL_CLAMAV_HOST` o programa diz o que falta e sai com código 0.

```
export RAL_CLAMAV_HOST=127.0.0.1 RAL_CLAMAV_PORT=3310
```

No Windows (`cmd`), uma linha por variável: `set RAL_CLAMAV_HOST=127.0.0.1` e `set RAL_CLAMAV_PORT=3310`. Compile e execute o projeto (`RALUploadScanExample.dpr` no Delphi, `ralUploadScanExample.lpi` no Lazarus).

## O que aparece na tela

Sem `RAL_CLAMAV_HOST`:

```
Set RAL_CLAMAV_HOST (and RAL_CLAMAV_PORT) to a ClamAV daemon (clamd with TCPSocket 3310).
```

Com o daemon (a saída abaixo veio de um servidor de teste que fala o protocolo `zINSTREAM` do `clamd`; com o `clamd` de verdade o nome da ameaça em `detail` é o da assinatura que ele reconhece):

```
notes.txt -> 200 received notes.txt
eicar.txt -> 422 {"type":"about:blank","title":"Unprocessable Content","status":422,"detail":"\"eicar.txt\" was refused: Eicar-Test-Signature","instance":"/upload"}
```

Se o `clamd` não responde ao `Ping`: `The clamd at 127.0.0.1:3310 did not answer.`

## Depois

Guia: [Antivírus em uploads](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/uploads-antivirus). Uma página com formulário de upload: [WebPagesExample](../WebPagesExample).
