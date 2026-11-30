# SMIMEExample

Assinar e cifrar e-mail com S/MIME, usando o `TRALSMIME`. S/MIME é o padrão em que a assinatura e a cifra de uma mensagem usam certificados X.509 (os mesmos da web), que a maioria dos programas de e-mail corporativos (Outlook, Apple Mail, Thunderbird) entende. A assinatura prova quem enviou e que nada foi alterado; a cifra deixa a mensagem legível só para quem tem a chave. Não precisa de OpenSSL: a criptografia é do próprio RAL.

## Passo a passo

1. Crie uma chave RSA de 2048 bits e um certificado para "Ana". Num uso real, o certificado vem de uma autoridade certificadora, num arquivo PFX (`PFXFile`, `PFXPassword`).
2. Monte o `TRALMailMessage`: aqui de Ana para ela mesma, para o exemplo caber num programa só.
3. `SignAndEncrypt` assina com a nossa chave e cifra para os certificados dos destinatários; o resultado vai para `smime.eml`, que um programa de e-mail com a chave pode abrir. Para só assinar ou só cifrar, há `Sign` e `Encrypt`.
4. `Open` é o lado de quem recebe: decifra e confere a assinatura contra os certificados em que se confia (`TrustedCertificates`). O `TRALSMIMEInfo` diz se veio cifrada, se a assinatura confere e se a cadeia do certificado é confiável.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Compile e execute; o programa sai sozinho e deixa `smime.eml` na pasta atual. Gerar a chave leva alguns segundos.

## O que aparece na tela

```
Making a 2048-bit RSA key and a certificate (a few seconds)...
Signed and encrypted, 4137 bytes in smime.eml
Opened "S/MIME test": encrypted=TRUE signed=TRUE signature valid=TRUE trusted=TRUE cipher=aes256-cbc
```

O tamanho muda a cada execução, porque a chave é nova.

## Depois

Guia: [S/MIME](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-smime). A mesma ideia com chaves PGP: [OpenPGPExample](../OpenPGPExample). Enviar o `.eml` pronto: `TRALSMTPClient.SendRaw`, no [MailExample](../MailExample).
