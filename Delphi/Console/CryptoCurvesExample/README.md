# CryptoCurvesExample

Programa de console com as primitivas de criptografia de curvas elípticas e a cifra autenticada do PascalRAL 2.0 (pacote `RALCryptoCurvesPackage`: `RALEd25519`, `RALCurve25519`, `RALHKDF`, `RALAESGCM`). São blocos usados por assinatura de mensagens, troca de chaves e e-mail seguro; aqui você vê cada um separado. Tudo é impresso em hexadecimal e o programa sai ao terminar, sem servidor.

Termos: **Ed25519** assina e verifica (quem tem a chave privada assina, qualquer um com a pública confere); **X25519** deixa duas pessoas chegarem ao mesmo segredo trocando só chaves públicas; **HKDF** deriva uma chave boa a partir desse segredo; **AES-256-GCM** cifra e ainda detecta qualquer alteração (a *tag* de 16 bytes) no texto e no cabeçalho autenticado (*AAD*).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. Ed25519: gere um par de chaves (a semente é a chave privada).
2. Assine a mensagem com a privada e verifique com a pública; uma mensagem alterada não confere.
3. X25519: Alice e Bob geram cada um o seu par e só trocam as chaves públicas.
4. Cada lado usa a sua privada e a pública do outro: os dois chegam ao mesmo segredo.
5. HKDF-SHA256: o segredo do acordo não serve direto como chave; o HKDF deriva 32 bytes dele.
6. AES-256-GCM cifra e autentica. O IV (12 bytes) nunca pode se repetir com a mesma chave; aqui vem de bytes aleatórios.
7. Decifre: a tag é conferida primeiro.
8. Um bit alterado no cifrado, ou um cabeçalho autenticado diferente, e a tag não confere: nada é devolvido.

## Como rodar

Pacotes: `PascalRAL` e `RALCryptoCurvesPackage`. Compile `RALCryptoCurvesExample.dpr` (Delphi) ou `ralCryptoCurvesExample.lpi` (Lazarus) e execute.

## O que aparece na tela

Os valores mudam a cada execução (as chaves e o IV são aleatórios); o que importa são os `sim` e `nao`:

```
--- Ed25519: assinar e verificar ---
semente (privada) = de00462acd132cc4e18090e57c8ef7a9f31d438d5e6b411af861be98f50cd926
chave pública     = 78f44db50866eba39f9cb6c084587621195a30bc5f225eea18c3b519d51aa9ce
assinatura        = a89e45c2f9bc4eccd99e148fd440591db50d239326665bc8e37001c2fb3c7924cc02887c67e07b275936021d72b587fae3e17582d307d32262cbf9705fcac207
verifica          = sim
mensagem alterada = nao (deve ser "nao")

--- X25519: acordo de chave entre Alice e Bob ---
pública da Alice  = 857d42925a0cc6a8f91e8a06cf801852bbca6652ddaf2d448acc81ba36868524
pública do Bob    = 9e0e30bfb951086649f9d9abae82a630f25a91ed2e53cfd9e5cdda62aa5dbd36
segredo da Alice  = e0041887825296ad71755cf7be78ac916b484c98f43cb51898af9ea6b502d25d
segredo do Bob    = e0041887825296ad71755cf7be78ac916b484c98f43cb51898af9ea6b502d25d
iguais            = sim

--- HKDF-SHA256 e AES-256-GCM ---
chave AES-256     = 6d105d54c49446036b662a4b7eef0ebe24b5baa202f3ce52222c25c2721b68d5
IV                = 603785cc0119422bf2d8e201
cifrado + tag     = 572f21c4abc2ac014ee4db8db7f06e8ad96dbaf1bc9954aa7fc52d0fd3605fd0c10273a76f19cb62
decifra           = sim -> "Texto secreto do exemplo"
cifrado alterado  = nao (deve ser "nao"; texto vazio: sim)
AAD alterado      = nao (deve ser "nao")
```

## Depois

Guia: [Criptografia de curvas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-curvas).
