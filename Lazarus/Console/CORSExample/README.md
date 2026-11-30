# CORSExample

CORS (Cross-Origin Resource Sharing) são os cabeçalhos `Access-Control-*` com que o servidor diz
a um navegador quais outros sites podem chamar a API. Antes de uma chamada entre sites o
navegador pergunta com um pedido `OPTIONS` (o "preflight"). Use quando uma página de outro
endereço consome a sua API.

## Passo a passo

1. `TRALCORSPlugin` com `Options.AllowOrigin` listando as origens aceitas (separadas por espaço ou
   vírgula; `*` é qualquer uma) e `Options.MaxAge` (por quanto tempo o navegador guarda a resposta
   do preflight). A rota precisa aceitar `OPTIONS` (`.Allow([amGET, amOPTIONS])`): o plugin só
   escreve os cabeçalhos numa rota assim.
2. O preflight de uma origem da lista volta com `Access-Control-Allow-Origin` igual à origem.
3. Uma origem que não está na lista não recebe `Access-Control-Allow-Origin`: o navegador bloqueia.
4. Um GET normal de uma origem da lista também leva `Access-Control-Allow-Origin`.

O servidor em si é o do [ConsoleApplication](../ConsoleApplication); a sonda (um cliente do próprio
programa, pelo motor InProc, sem porta) envia o cabeçalho `Origin` e imprime o status e os
cabeçalhos CORS.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
OPTIONS from https://app.example.com -> 200
   Access-Control-Allow-Origin: https://app.example.com
   Access-Control-Allow-Methods: GET, OPTIONS
   Access-Control-Max-Age: 600
OPTIONS from https://evil.example.net -> 200
   Access-Control-Allow-Origin: (none)
   Access-Control-Allow-Methods: GET, OPTIONS
   Access-Control-Max-Age: 600
GET from https://admin.example.com -> 200
   Access-Control-Allow-Origin: https://admin.example.com
   Access-Control-Allow-Methods: GET, OPTIONS
   Access-Control-Max-Age: 600
```

## Depois

Guias: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) e [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximo: [BasicAuthExample](../BasicAuthExample).
