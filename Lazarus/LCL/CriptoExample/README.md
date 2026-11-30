# CriptoExample (Lazarus, LCL)

Cifra e decifra texto com **AES** (128, 192 ou 256 bits) e codifica em **base64**, usando `TRALHashes.Encrypt`, `Decrypt`, `toBase64` e `fromBase64` (unit `RALHashes`). Use quando precisar guardar ou enviar um texto cifrado com uma chave compartilhada. Base64 é só uma codificação (sem chave, sem segredo): serve para transportar bytes como texto.

## Passo a passo

1. O formulário (`Unit1.lfm`) tem `Edit1` (o texto) e `Edit2` (a chave). Os botões de cifrar usam `EncryptClick` e os de decifrar `DecryptClick`, ligados no designer; o `Tag` de cada botão é a cifra (`TRALCriptoType`: 1 = `crAES128`, 2 = `crAES192`, 3 = `crAES256`).
2. `EncryptClick` chama `TRALHashes.Encrypt(texto, chave, cifra)`. O resultado é base64 (IV, dados e um HMAC de conferência), por isso cabe em qualquer caixa de texto. Cifrar o mesmo texto duas vezes dá resultados diferentes: o IV (um valor aleatório de cada cifragem) muda.
3. `DecryptClick` chama `TRALHashes.Decrypt(texto, chave, cifra)` sobre o que o `Encrypt` gerou (cole o resultado em `Edit1`). Chave errada, cifra diferente ou texto alterado falham na conferência e levantam `ERALException`.
4. `EncodeClick` e `DecodeClick` chamam `toBase64` e `fromBase64`.

## Como rodar

Pacote: `PascalRAL` (nenhum motor é necessário: o exemplo não abre servidor nem cliente). Abra `CriptoExample.lpi` no Lazarus e execute (F9), ou compile pela linha de comando:

```
lazbuild CriptoExample.lpi          # bash
lazbuild .\CriptoExample.lpi        # PowerShell
```

## O que aparece na tela

Com o texto `hello`, a chave `secret` e o botão `AES256` de cifrar, o memo mostra algo como (o valor muda a cada clique):

```
vwNviosiZuCTQW7wb+0VKjVf01k2s13w6pqocxdoysEg0bszTZPYQ56IKpOWlk7kVAe2knShFTBy3JDQQV1wxw==
```

Colando esse texto em `Edit1` e clicando `AES256` de decifrar, volta `hello`. Com outra chave:

```
[RAL 1036] Encrypted data failed integrity check: wrong key or altered content.
```

`Encode` de `hello` mostra `aGVsbG8=`, e `Decode` de `aGVsbG8=` volta `hello` (saída real, rodada em um programa de console).

## Depois

Para o HMAC, veja o [HashExample](../HashExample). Para o corpo de uma requisição HTTP cifrado entre servidor e cliente, veja o [CriptoPluginExample](../../LCL/CriptoPluginExample). Guia: [Criptografia](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-externa).
