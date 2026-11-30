# OpenPGPExample

Assinar e cifrar e-mail com OpenPGP (PGP/MIME), usando o `TRALOpenPGP`. OpenPGP é o padrão das chaves PGP e do GnuPG: em vez de certificados emitidos por uma autoridade, cada pessoa tem um par de chaves e troca a chave pública com quem quer se corresponder. A assinatura prova quem enviou e que nada foi alterado; a cifra deixa a mensagem legível só para o dono da chave. Não precisa de GnuPG: a criptografia é do próprio RAL.

## Passo a passo

1. Crie uma chave Ed25519 (com uma subchave Curve25519 para cifrar) no chaveiro, `KeyRing`, e diga qual assina (`SignerKey`). Num uso real, importe a chave exportada do GnuPG (`KeyFile`).
2. Monte o `TRALMailMessage`: aqui de Ana para ela mesma, para o exemplo caber num programa só.
3. `SignAndEncrypt` assina e cifra; os destinatários vêm de To/Cc/Bcc, procurados no chaveiro pelo e-mail. O resultado vai para `openpgp.eml`, que um programa de e-mail com a chave abre.
4. `Open` é o lado de quem recebe: decifra e confere a assinatura. O `TRALPGPInfo` diz se veio cifrada, se a assinatura confere e quem assinou.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Compile e execute; o programa sai sozinho e deixa `openpgp.eml` na pasta atual.

## O que aparece na tela

```
Signed and encrypted, 1351 bytes in openpgp.eml
Opened "OpenPGP test": encrypted=TRUE signed=TRUE signature valid=TRUE signer=ana@example.com
```

O tamanho muda a cada execução, porque a chave é nova.

## Depois

Guia: [OpenPGP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-openpgp). A mesma ideia com certificados X.509: [SMIMEExample](../SMIMEExample).
