# PasswordListExample

Um login Basic precisa saber a senha de cada usuário, mas ela nunca deve ficar guardada: guarda-se só o *hash* (um resumo lento e irreversível da senha). O `TRALPasswordList` é a lista de usuários e hashes que o `TRALServerBasicAuth` usa para conferir. Os algoritmos de hash em si estão em [PasswordHashExample](../PasswordHashExample); aqui está a lista ligada a um login.

Cliente e servidor ficam no mesmo programa, em memória (motor InProc). O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Montar a lista:** `SetPassword('ana', ...)` guarda só o hash (Argon2id por padrão); o exemplo mostra o começo dele. As mesmas linhas `usuario:hash` podem ficar num arquivo (`FileName`, o formato do `htpasswd`).
2. **Ligar no login:** `ServerAuth.Passwords := Users`; sem `OnValidate`, o Basic confere a senha ali.
3. **Experimentar:** senha certa (200), senha de outro usuário (401) e usuário que não existe (401). Usuário desconhecido gasta o mesmo tempo que senha errada, então o tempo não revela quem existe.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginAuthPackage` e `RALCryptoPasswordPackage`. Compile e execute (leva alguns segundos: o hash gasta tempo de propósito).

## O que aparece na tela

```
stored for ana: $argon2id$v=19$m=19456,t=2,p=1$k6Ew6QZes...
ana / ana-password: 200 hello ana
ana / bia-password: 401
zed / whatever: 401
```

(Saída do Lazarus no Linux; o sal muda a cada execução.)

## Depois

- Os algoritmos e o refazer de hashes fracos: [PasswordHashExample](../PasswordHashExample).
- Guia: [Senhas, revogação e TOTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas). Quem erra a senha demais: [BruteForceExample](../BruteForceExample).
