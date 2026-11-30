# CriptoPluginExample (Lazarus, LCL)

Cifra o **corpo** das requisições e das respostas entre um servidor e um cliente RAL, com o plugin `TRALCriptoPlugin` (unit `RALContent`) no servidor e `CriptoOptions` no `TRALClient`. A cifra é AES (CBC com IV e um HMAC conferido em tempo constante) e a chave é a mesma nos dois lados. Use quando o corpo não pode trafegar em claro e você controla o servidor e o cliente (os dois lados são RAL; um cliente HTTP comum não sabe decifrar). Cifrar o corpo não substitui o HTTPS: o cabeçalho, o caminho e o endereço continuam visíveis.

## Passo a passo

Os passos estão numerados no fonte (`Server/Principal.pas` e `Client/Principal.pas`).

**Servidor** (`Server`, motor fpHTTP):

1. O plugin é um componente do formulário (`Principal.lfm`): `Server` é o servidor que ele protege e `Key` é a chave combinada com os clientes (`my secret key`: troque pela sua). Não há código para cifrar nada.
2. A rota `echo` é uma rota comum, só para `POST`, criada em `FormCreate`.
3. O handler lê o corpo já decifrado (`ARequest.RequestText`) e o que ele responde sai cifrado. Com o plugin, **um corpo em claro nunca chega ao handler**: `Required` (ligado por padrão quando há `Key`) responde 415 para um corpo em claro e 406 para um cliente que não aceita a cifra.

**Cliente** (`Client`):

1. `cliente` (`TRALClient`) tem no formulário o endereço (`http://localhost:8000`), o motor (fpHTTP) e `CriptoOptions`: `CriptType = crAES256` e a mesma `Key` do servidor.
2. *Encrypted* manda o texto do campo com a cifra ligada: o corpo vai cifrado e a resposta é decifrada antes de você lê-la. *In clear* faz a mesma chamada com `crNone`, o corpo em claro, e o servidor recusa.
3. O status e o texto da resposta aparecem no memo, como em qualquer cliente.

O que o plugin confere além do segredo: cada troca leva um `Encription-Nonce` (a hora em segundos e um número aleatório) coberto pelo HMAC, junto com o método e o sentido. O servidor recusa (400) um nonce fora da janela `ReplayWindow` (300 segundos por padrão: **os relógios dos dois lados precisam concordar nessa margem**) e um corpo cifrado que ele já viu (repetir uma requisição gravada). Uma chave diferente nos dois lados falha na conferência do HMAC.

## Como rodar

Rode antes o servidor, depois o cliente. Pacotes dos dois: `PascalRAL` e `fphttpral` (o plugin e a cifra estão no `PascalRAL`; não é preciso nenhum pacote de banco). Abra o projeto e execute, ou compile pela linha de comando:

```
lazbuild Server/CriptoPluginServer.lpi        # bash
lazbuild .\\Server\\CriptoPluginServer.lpi      # PowerShell
lazbuild Client/CriptoPluginClient.lpi
```

No cliente, deixe o texto `hello` e clique em *Encrypted* e depois em *In clear*. Os formulários só foram compilados (não foram abertos numa sessão com tela); as respostas abaixo são a saída real de um programa de console com o mesmo servidor e o mesmo cliente (motor fpHTTP).

## O que aparece na tela

O servidor mostra uma janela com o endereço `POST http://localhost:8000/echo`. O memo do cliente recebe uma linha por clique:

```
200 the server read: hello
200 the server read: second
415 This server only reads encrypted bodies: send it with the cipher (Content-Encription).
200 the server read: third
```

Com uma chave diferente no cliente, o servidor não consegue decifrar e responde `500 Internal Server Error`.

## Depois

Guia: [Criptografia](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-externa) e [Plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/plugins). Para só cifrar um texto, sem rede: [CriptoExample](../CriptoExample). Versão em [Delphi](../../../Delphi/VCL/CriptoPluginExample).
