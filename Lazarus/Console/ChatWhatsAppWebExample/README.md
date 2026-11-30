# ChatWhatsAppWebExample

WhatsApp **sem API oficial** com o `TRALChatWhatsAppWeb`: a aplicação entra como um *aparelho vinculado* (os "Aparelhos conectados" do WhatsApp: o aplicativo do celular continua sendo o principal e autoriza outros) de um número comum, pelo mesmo protocolo do WhatsApp Web, pareia (vincula o aparelho ao número) por QR ou por código e responde ao texto que recebe. Não precisa de servidor público.

> [!CAUTION]
> **Aviso de banimento.** Isto **não usa a API oficial do WhatsApp** e viola os termos dele: o número **pode ser banido** (mais ainda com envio em massa) e o protocolo **muda sem aviso**. Use um **número de teste, nunca o principal**, e mande poucas mensagens. O programa mostra este aviso na tela ao iniciar e só conecta com `RAL_WAWEB_TEST=yes`, que diz que o número é de teste. Para produção prefira a API oficial ou um gateway.

## O que você precisa

Um número de teste com WhatsApp em um celular. `RAL_WAWEB_TEST=yes` libera a conexão. `RAL_WAWEB_PHONE` (só dígitos, com o código do país, por exemplo `5531999998888`) pede o **código de pareamento**; sem ele o programa imprime o texto do **QR** (`OnQRCode`), que você desenha como QR e escaneia. Sem as variáveis o programa diz o que falta e sai com código 0; **ele nunca se conecta a um serviço de verdade sem a sua conta**.

## Passo a passo

1. O robô recebe a mensagem em `OnMessage` e responde com `Bot.Reply`; `Bot.PersistFile` guarda o estado do robô (as sessões de conversa) no arquivo `wawebsession.store`, ao lado de onde o programa roda. É esse arquivo que evita parear de novo: ele guarda as chaves do aparelho vinculado, então a próxima execução entra direto, sem QR nem código. Apague-o para vincular outra vez.
2. O canal (`TRALChatWhatsAppWeb`) avisa em `OnQRCode` o texto do QR na primeira vez e em `OnLoggedIn` quando o aparelho vincula.
3. `Active := True`: uma thread conecta, faz o handshake e fica esperando o pareamento.
4. Pelo código: `RequestPairingCode(telefone)` enquanto o estado é `cwsPairing` (o estado do canal à espera do pareamento; `cws` vem de *channel WhatsApp state*) devolve 8 caracteres, que você digita no celular em *Aparelhos conectados > Conectar com número de telefone*. O QR é o desenho que o celular escaneia no lugar do código; `OnQRCode` entrega só o texto dele, e você o desenha com qualquer biblioteca de QR. Pelo QR: escaneie em *Aparelhos conectados > Conectar um aparelho*.

O resto (o robô, as rotas) está em [ChatBotExample](../ChatBotExample). Cada mensagem recebida é devolvida com "You said ...".

## Como rodar

Pacotes: `RALModuleChatPackage`, `RALModuleChatWhatsAppWebPackage` (que traz `RALNetPackage`, `RALModuleWebSocketPackage`, `RALCryptoCurvesPackage` e `RALModuleProtobufPackage`) e `PascalRAL`. Com OpenSSL (a biblioteca de criptografia que o RAL carrega para conexões seguras) ao lado do executável. Compile, defina as variáveis e execute.

## O que aparece na tela

Sem as variáveis (o que foi provado aqui, sem conta):

```
WARNING: WhatsApp Web without the official API can get the number BANNED. Use a test number, never your main one.
Set RAL_WAWEB_TEST=yes (the number is a test number) and, to pair by code, RAL_WAWEB_PHONE (see the README). Nothing was connected.
```

Com as variáveis, aparecem `Pairing code to type on the phone: XXXXXXXX` (ou `QR text ...`), `Linked as <jid>...` e `received: ...` a cada mensagem. Não provado aqui: exige um número de teste.

## Depois

Guia: [Chatbot no WhatsApp Web](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-whatsapp-web). Alternativas: [ChatGatewayExample](../ChatGatewayExample) e a API oficial.
