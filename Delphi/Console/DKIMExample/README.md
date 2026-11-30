# DKIMExample

Assinar e verificar uma mensagem com DKIM. DKIM é a assinatura digital que o servidor de origem põe no cabeçalho do e-mail: quem recebe confere com a chave pública que o domínio do remetente publica no DNS (o sistema de nomes da internet), e assim sabe que a mensagem veio mesmo daquele domínio e não foi alterada no caminho. Use para que o seu e-mail não caia na caixa de spam.

## Passo a passo

1. Configure o `TRALDKIMSigner` (quem assina): `Domain`, `Selector` (um nome que permite ter várias chaves) e a chave privada. Aqui é uma chave Ed25519 criada na hora (`Algorithm := dkaEd25519SHA256`); num uso real, uma chave RSA em `PrivateKeyFile`.
2. `KeyRecord` é o texto TXT que vai ao DNS, em `q1._domainkey.example.com`.
3. `SignTo` escreve a linha `DKIM-Signature` e depois a mensagem. Um `TRALSMTPClient` com a propriedade `DKIM` ligada ao assinador faz isso dentro do `Send`.
4. O `TRALDKIMVerifier` (quem confere) acha a chave pelo evento `OnKeyLookup`. Um verificador de verdade consulta o DNS; aqui devolvemos a nossa própria chave, então não há rede. `Verify` devolve um resultado por assinatura.
5. Mude um byte do corpo e confira de novo: a assinatura deixa de valer.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage`. Compile e execute; o programa sai sozinho.

## O que aparece na tela

```
DNS TXT: v=DKIM1; k=ed25519; p=9aM10kQe5MLft+Etf8eNzipQ7Yi3MZxx+ArL/EaOyxw=
signed message: d=example.com s=q1 ed25519-sha256 -> pass 
tampered message: d=example.com s=q1 ed25519-sha256 -> fail body hash did not verify
```

A chave muda a cada execução.

## Depois

Guia: [Enviar e-mail](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-envio) e [Verificar o que chega](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-verificacao). Verificar também SPF e DMARC: [MailVerifierExample](../MailVerifierExample). Enviar a mensagem: [MailExample](../MailExample).
