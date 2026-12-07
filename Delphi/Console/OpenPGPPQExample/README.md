# OpenPGPPQExample

Assinar e cifrar e-mail com uma chave OpenPGP pós-quântica (RFC 9980), usando o `TRALOpenPGP`. A chave é híbrida: assina com ML-DSA-65 e Ed25519 e cifra com ML-KEM-768 e X25519. As duas metades de cada operação precisam valer, então a mensagem continua segura se uma das duas famílias de algoritmos for quebrada um dia. Não precisa de GnuPG: a criptografia é do próprio RAL.

## Passo a passo

1. `KeyVersion := pkv6` e `KeyKind := pkkEd25519PostQuantum`, depois `GenerateKey` cria a chave no chaveiro. Outras opções de `KeyKind`: `pkkEd448PostQuantum`, `pkkSLHDSA128s`, `pkkSLHDSA128f` e `pkkSLHDSA256s`.
2. Monte o `TRALMailMessage`: aqui de Ana para ela mesma, para o exemplo caber num programa só.
3. `SignAndEncrypt` assina e cifra. Como todos os destinatários têm chave v6, o conteúdo sai em AEAD (SEIPD v2). O resultado vai para `openpgp-pq.eml`.
4. `Open` decifra e confere as duas assinaturas; o `TRALPGPInfo` diz se veio cifrada, se a assinatura confere e quem assinou.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Compile e execute; o programa sai sozinho e deixa `openpgp-pq.eml` na pasta atual.

## O que aparece na tela

```
Key 2F1504F2...(64 hexadecimais)
Public key: 18554 characters
Signed and encrypted, 7551 bytes in openpgp-pq.eml
Opened "Post-quantum OpenPGP test": encrypted=TRUE signed=TRUE signature valid=TRUE signer=ana@example.com
```

Os valores mudam a cada execução, porque a chave é nova.

## Depois

Guia: [OpenPGP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-openpgp), seção de chaves v6 e pós-quânticas. O GnuPG 2.4 não lê essas chaves; para trocar mensagens com ele use [OpenPGPExample](../OpenPGPExample).
