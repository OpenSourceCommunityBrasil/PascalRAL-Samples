# TOTPExample

*TOTP* é o código de 6 dígitos que muda a cada 30 segundos, dos aplicativos autenticadores (Google Authenticator, Authy...): serve de segundo fator no login. O servidor e o aplicativo dividem um segredo; os dois calculam o mesmo código a partir dele e da hora. É Pascal puro, sem DLL. Use para pedir um código além da senha.

Não há servidor neste exemplo: a conferência do código vai onde estiver o seu login.

## Passo a passo

1. **Segredo:** `NewSecret` cria o segredo do usuário e `URI` dá o endereço `otpauth://`, que o aplicativo lê como QR code.
2. **Código:** `Code(Secret)` é o código deste momento (o aplicativo calcula o mesmo).
3. **Conferir:** `Verify(Secret, Code)` diz se o código vale; um código errado é recusado.
4. **Relógio diferente:** o relógio do celular pode estar um pouco fora; por isso o código do período anterior ainda passa (`Window`) e o de dois minutos atrás, não.
5. **Uma vez só:** com `Store` e o usuário em `Verify(Secret, Code, 'ana')`, um código vale uma vez; mandar o mesmo de novo é recusado.

## Como rodar

Pacotes: `PascalRAL`. Compile e execute.

## O que aparece na tela

```
secret: PGPF2DPT6XYCT7RAHRPCATCRC4TR5CXY
address: otpauth://totp/RAL%20Example:ana?secret=PGPF2DPT6XYCT7RAHRPCATCRC4TR5CXY&algorithm=SHA1&digits=6&period=30&issuer=RAL%20Example
code now: 742672
right code: TRUE
wrong code: FALSE
30 seconds ago: TRUE
2 minutes ago: FALSE
first use: TRUE
same code again: FALSE
```

(Saída do Lazarus no Linux; o segredo e o código mudam a cada execução.)

## Depois

- Guia: [Senhas, revogação e TOTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas).
- Para pedir o código no login que entrega o token, confira com `Verify` dentro do `OnGetToken` do [JWTAuthExample](../JWTAuthExample).
