# HashExample (Lazarus, LCL)

Calcula o **HMAC** de um texto com a família SHA-2, usando `TRALHashes.GetHash` (unit `RALHashes`). HMAC é um hash que usa uma chave: só quem tem a mesma chave chega ao mesmo valor. Use quando precisar assinar uma mensagem com um segredo compartilhado, por exemplo para conferir um webhook.

## Passo a passo

1. O formulário (`Unit1.lfm`) tem `Edit1` (o texto) e `Edit2` (a chave). Os seis botões usam o mesmo evento `HashClick`, ligado no designer (`OnClick`), e o `Tag` de cada botão é o algoritmo (`THashType`, na ordem dos botões: 0 = SHA-224, 1 = SHA-256, 2 = SHA-384, 3 = SHA-512, 4 = SHA-512/224, 5 = SHA-512/256).
2. `HashClick` chama `TRALHashes.GetHash(texto, chave, algoritmo)`, que devolve o HMAC como texto em base64.
3. O resultado vai para o `Memo1`.

## Como rodar

Pacote: `PascalRAL` (nenhum motor é necessário: o exemplo não abre servidor nem cliente). Abra `HashExample.lpi` no Lazarus e execute (F9), ou compile pela linha de comando:

```
lazbuild HashExample.lpi          # bash
lazbuild .\HashExample.lpi        # PowerShell
```

## O que aparece na tela

Com o texto `hello`, a chave `secret` e o botão `HMACSHA2_256`, o memo mostra (saída real da mesma chamada, rodada em um programa de console):

```
iKqz7ejTrflNJquQ07r9SiCDBww7zOnAFO4EpEOEfAs=
```

Com `HMACSHA2_512_256`:

```
4aKF0DF/fM6JrLVkL7boL8FtFKtYiwpavMfCDqdIWU4=
```

## Depois

Para cifrar e decifrar com AES e para o base64, veja o [CriptoExample](../CriptoExample). Guia: [Criptografia](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-externa).
