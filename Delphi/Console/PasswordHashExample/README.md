# PasswordHashExample

Gera, confere e refaz hashes de senha com o PascalRAL 2.0 (pacote `RALCryptoPasswordPackage`, Pascal puro, sem DLL). Nunca se guarda a senha, nem um MD5/SHA dela: guarda-se um *hash de senha*, lento de propósito e com sal (um valor aleatório misturado à senha, que faz duas senhas iguais terem hashes diferentes e inutiliza tabelas prontas de hashes). Use quando seu servidor guarda usuários e senhas (por exemplo atrás de um `Basic`).

## Passo a passo

1. **Gerar:** `TRALPasswordHasher.Options.Algorithm` escolhe Argon2id (padrão), bcrypt, scrypt ou PBKDF2 (quatro algoritmos feitos para gastar tempo e memória de propósito; o custo, como o número de repetições, é o quanto cada um gasta); `Hash` devolve um texto só, com algoritmo, custo, sal e hash, pronto para guardar. O exemplo mostra o tempo de cada um.
2. **Conferir:** `Verify(senha, hash)` lê do próprio texto como o hash foi feito, então qualquer algoritmo se confere do mesmo jeito (inclusive hashes de outras ferramentas no mesmo formato).
3. **Refazer:** o exemplo usa dois objetos `TRALPasswordHasher`: `Hasher`, que varia o algoritmo no passo 1, e `Policy`, que guarda as configurações de hoje (os valores padrão) e serve de régua. Um hash feito com custo menor que o de hoje (aqui, bcrypt custo 4) ainda confere, mas `Policy.NeedsRehash` diz que está fraco. No login, com a senha certa na mão, troque por um novo.

As mesmas operações existem como funções soltas: `RALPasswordHash`, `RALPasswordVerify` e `RALPasswordNeedsRehash`.

## Como rodar

Pacotes: `PascalRAL` e `RALCryptoPasswordPackage`. Compile e execute (leva alguns segundos: gastar tempo é o ponto).

## O que aparece na tela

```
Argon2id (140 ms)
  $argon2id$v=19$m=19456,t=2,p=1$8m0TvcMrv7EAJk3CtpD27g$Q1J...
  right password: TRUE, wrong password: FALSE
bcrypt (67 ms)
  $2b$10$ThlRMPWJjlGe8cnjvBPqpe/oWqCqJavP0GFyMhCvyn0rVDFMBCsQy
  right password: TRUE, wrong password: FALSE
scrypt (1576 ms)
  $scrypt$ln=17,r=8,p=1$eKDxEebzwRYDd72EqQK7mw$Dm/RS3CobZd8...
  right password: TRUE, wrong password: FALSE
PBKDF2-SHA256 (3929 ms)
  $pbkdf2-sha256$i=600000,l=32$xtgOPPgJbQGLp1LXxyFscA$1MMMo...
  right password: TRUE, wrong password: FALSE
Stored hash: $2b$04$YaYCS2.0cB/Q3LizoJWx0O6awvzxMwMbC.W0g6TOmGSkYHoL.6o8m
  needs rehash: TRUE
After the login: $argon2id$v=19$m=19456,t=2,p=1$p2fA5kx+DOCn6pgSddGgyg$4Ff...
  needs rehash: FALSE
```

(Saída do Lazarus no Linux; o sal muda a cada execução e os tempos, com a máquina.)

## Depois

Guia: [Senhas, revogação e TOTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas).
