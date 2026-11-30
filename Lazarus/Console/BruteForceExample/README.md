# BruteForceExample

Bloqueio de um endereço depois de N senhas erradas (`TRALBruteForcePlugin`). Quem
chuta senha vira 403 em tudo, até a senha certa, até o bloqueio acabar: ele dura `ExpirationTime`, que por padrão é 30 minutos (a contagem em milissegundos; o exemplo não a altera). Use em
qualquer servidor com login Basic, Digest ou JWT.

## Passo a passo

1. O plugin conta as senhas recusadas do endereço (quem decide se uma tentativa conta como senha errada é o próprio login, Basic, Digest ou JWT, que sabe se conferiu uma senha e a recusou) e, em `MaxTry`, passa a responder 403. O motor InProc (liga cliente e servidor no mesmo processo, sem porta) diz que o pedido
   vem de `127.0.0.1`. O cliente RAL repete uma vez o pedido que levou 401, então cada senha errada conta duas vezes: com `MaxTry := 4`, duas senhas erradas dão 401 e a terceira já leva 403.
2. Com o endereço bloqueado, todo pedido leva 403, mesmo com a senha certa: o bloqueio vale para o endereço, não para a senha.
3. `Unblock` tira o bloqueio (sozinho ele acaba após `ExpirationTime`) e o pedido
   normal passa (200).

O servidor é o do [ConsoleApplication](../ConsoleApplication) mais um login Basic; só serve para dar o que contar.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginAuthPackage`. Compile e execute.

## O que aparece na tela

```
password "wrong1" -> 401
password "wrong2" -> 401
password "wrong3" -> 403
password "secret" -> 403
password "secret" -> 200
```

## Depois

Guia: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca). Próximos: [FloodExample](../FloodExample), [IPListExample](../IPListExample).
