# AdvancedHttpExample

> **Experimental.** O motor AdvancedHTTP (pacote `advancedhttpral`, sobre a biblioteca [AdvancedHTTPServer](https://github.com/CynicRus/AdvancedHTTPServer)) exige o **FPC 3.3.1 ou mais novo**; com outro compilador a unit do motor compila vazia e este programa não compila. A biblioteca tem defeitos no Windows (trava requisições em keep-alive, perde o corpo das respostas em TLS, derruba o processo com corpo de requisição em chunks) e só um servidor pode estar ativo por processo.

Um motor é a unidade que abre a porta e fala HTTP; este é um servidor HTTP em Pascal puro. Só Lazarus. Servidor e cliente rodam no mesmo programa, que sai ao terminar. O básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. O servidor é o `TRALAdvancedHTTPServer`, na porta 8000, com as rotas `hello` e `stream`; as rotas são as de qualquer motor.
2. `stream` responde em pedaços: `BeginStream` fixa o status e cada `Send` é um pedaço (3, com 100 ms entre eles).
3. Não há cliente AdvancedHTTP: o `TRALClient` usa o motor `fpHTTP` (`EngineType := 'fpHTTP'`) e chama `/hello`.
4. Um `Get` com um procedimento lê `/stream` pedaço a pedaço, conforme chega.

Para HTTPS (fora do Windows), ligue um `TRALSSLPlugin` (`CertFile`, `KeyFile`, PEM, chave sem senha) ao servidor antes de ativá-lo; o `SSL` do motor não é lido e chame uma URL `https://`.

## Como rodar

Com o FPC 3.3.1+, a pasta `src` da AdvancedHTTPServer no caminho de unidades (variável de ambiente `ADVANCEDHTTPSERVER`) e os pacotes `PascalRAL`, `advancedhttpral` e `fpHTTPRAL`, compile `ralAdvancedHttpExample.lpi` e execute.

## O que aparece na tela

```
RALServer (AdvancedHTTP) running on Port 8000
GET /hello -> 200 "Hello from AdvancedHTTP"
GET /stream (pieces arrive as the server sends them):
  got: piece 1 (...)
  got: piece 2 (...)
  got: piece 3 (...)
  status 200
```

Os números entre parênteses são a hora de chegada de cada pedaço. Saída pelo formato do fonte: o exemplo não foi executado aqui (a biblioteca não foi achada pelo compilador desta máquina).

## Depois

Guia: [Motor AdvancedHTTP](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-advancedhttp). Vizinho: [Http2Example](../Http2Example).
