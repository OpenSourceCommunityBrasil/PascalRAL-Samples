# MailVerifierExample

Verificar de onde veio uma mensagem recebida: SPF (o endereço que enviou pode enviar por aquele domínio?), DKIM (a assinatura confere?) e DMARC (o que o domínio do remetente manda fazer). O `TRALMailVerifier` usa o `TRALDNSResolver` e escreve o cabeçalho `Authentication-Results`. Use no `OnMessage` de um servidor SMTP para recusar mensagens forjadas.

**Antes de rodar:** o DNS de `example.com` aqui é uma **zona falsa** do próprio exemplo (nenhuma consulta sai para a rede), por isso o resultado é sempre o mesmo.

## Passo a passo

1. Diga ao verificador onde está o DNS: `Verifier.Resolver`. Deixado vazio, ele usa os servidores de DNS do sistema. **Aqui o resolvedor é uma subclasse do próprio exemplo** (`TZone`, que sobrescreve o `Query` virtual) com uma zona fixa de `example.com`: o SPF `v=spf1 ip4:192.0.2.10 -all`, a chave DKIM do seletor `mail` (o *seletor* é o nome que escolhe qual chave do domínio assinou; a chave pública fica no DNS em `mail._domainkey.example.com`) e a política `v=DMARC1; p=reject`. `example.com` não publica esses registros de verdade, e assim o exemplo não depende de rede.
2. `AuthServId` é o nome deste servidor nos veredictos: aparece no começo do cabeçalho `Authentication-Results` (aqui, `mx.example.net`), para quem lê saber quem fez a conferência.
3. `Verify(IP, HELO, MAIL FROM, mensagem, resultado)` confere uma mensagem. O HELO é o nome com que o servidor remetente se apresenta no começo da conversa SMTP, e o MAIL FROM é o endereço de envelope (de onde o SPF parte). Neste exemplo as duas estão em arquivo ao lado do programa: `good.eml` (assinada por `example.com`, enviada de `192.0.2.10`, o servidor que o SPF autoriza) e `forged.eml` (diz ser a mesma Ana, sem assinatura, enviada de `203.0.113.66`). Dentro de um servidor SMTP use `VerifyMessage`, que tira IP e HELO da sessão.
4. O resultado traz um veredicto por mecanismo (`SPF`, `DKIM`, `DMARC`) e `ShouldReject`, verdadeiro quando o DMARC falhou e a política é rejeitar.
5. `AuthenticationResults` é o cabeçalho `Authentication-Results` (o padrão que registra, dentro da mensagem, o veredicto de SPF, DKIM e DMARC) pronto para pôr na frente da mensagem que você guarda.

## Como rodar

Pacotes: `RALModuleMailPackage`, `RALNetPackage` e `PascalRAL`. Execute a partir da pasta do exemplo (onde estão `good.eml` e `forged.eml`; o programa também procura ao lado do executável). Não precisa de rede nem de OpenSSL.

## O que aparece na tela

```
good.eml sent from 192.0.2.10
  SPF:   pass
  DKIM:  pass (d=example.com)
  DMARC: pass, reject it: FALSE
  Authentication-Results: mx.example.net;
 spf=pass smtp.mailfrom=ana@example.com;
 dkim=pass header.d=example.com header.s=mail;
 dmarc=pass (p=reject dis=none) header.from=example.com
forged.eml sent from 203.0.113.66
  SPF:   fail
  DKIM:  no signature
  DMARC: fail, reject it: TRUE
  Authentication-Results: mx.example.net;
 spf=fail smtp.mailfrom=ana@example.com;
 dkim=none;
 dmarc=fail (p=reject dis=reject) header.from=example.com
```

## Depois

Guia: [Verificar o que chega](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-verificacao). Para assinar o que você envia, veja [MailExample](../MailExample).
