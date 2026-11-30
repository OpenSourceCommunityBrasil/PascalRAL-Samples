# POP3ClientExample

Listar e baixar mensagens por POP3 com o `TRALPOP3Client`. POP3 serve para baixar tudo e apagar do servidor (uma caixa de entrada de pedidos, por exemplo); para ler sem tirar do servidor, use IMAP.

**Rode o [POP3ServerExample](../POP3ServerExample) antes**: este programa se conecta a ele (`RAL_POP3_HOST` e `RAL_POP3_PORT`, padrão `127.0.0.1:1110`; `RAL_POP3_USER` e `RAL_POP3_PASSWORD`, padrão `ana` e `secret`).

## Passo a passo

1. Diga onde está a caixa e quem a lê: `Host`, `Port`, `UserName`, `Password`. `Security := msNone` é só para esta demonstração local; na internet use `msImplicitTLS` (porta 995) ou STARTTLS.
2. `Stat` conecta, entra e diz quantas mensagens há e quantos bytes.
3. `UIDL` traz identificadores que duram entre sessões, que o programa só imprime (`[1795861351.1]` na saída). É a chave que uma aplicação de verdade guardaria para reconhecer as mensagens que já baixou e não baixar duas vezes a mesma (o número da mensagem na sessão muda a cada conexão; o UID não). O exemplo não guarda nada.
4. `Retrieve` baixa cada mensagem para um `TRALMailMessage`; `Delete` só a marca para apagar.
5. `Disconnect` (QUIT) é que faz o servidor apagar o que foi marcado. Se o programa cair antes, nada é apagado.

Sem o servidor no ar o exemplo diz que não conseguiu ler a caixa e sai com código 0.

## Como rodar

Pacotes: `RALModuleMailPackage`, `RALNetPackage` e `PascalRAL`. Com o `POP3ServerExample` rodando, compile e execute este.

## O que aparece na tela

```
The mailbox has 1 message(s), 332 bytes.
#1 [1795861351.1] "Your order was shipped" from bob@example.org: Hello Ana, order 1234 left the warehouse today.
Done: downloaded and deleted 1 message(s).
```

Os 332 bytes e o UID são os de uma execução: o tamanho fica por volta disso e o UID muda a cada mensagem.

Rodando **este cliente** de novo (sem reiniciar o servidor), a caixa está vazia (`The mailbox has 0 message(s), 0 bytes.`), porque a mensagem foi apagada.

## Depois

Guia: [Ler a caixa postal](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixa). Exemplo anterior: [POP3ServerExample](../POP3ServerExample); para pastas, busca e marcações, veja [MailboxServerExample](../MailboxServerExample) (IMAP).
