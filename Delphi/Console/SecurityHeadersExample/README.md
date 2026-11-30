# SecurityHeadersExample

Os cabeçalhos de segurança da resposta (`TRALSecurityHeadersPlugin`), que instruem o navegador a se proteger:
`X-Content-Type-Options` (não adivinhar o tipo do conteúdo), `X-Frame-Options` (proibir a página dentro de um quadro de outro site), `Referrer-Policy` (não revelar de onde veio o clique), e com HTTPS
`Strict-Transport-Security` (HSTS: o navegador só volta por HTTPS) e `Content-Security-Policy` (CSP: de onde a página pode carregar scripts e imagens). O padrão é não mandar nenhum.
Use em toda API ou página exposta a navegadores.

Cuidado com a CSP: não a ligue onde um `WebModule` ou o Swagger servem páginas, porque a regra bloqueia os scripts e estilos dessas páginas.

## Passo a passo

1. Sem o plugin a resposta não traz nenhum dos cabeçalhos.
2. `TRALSecurityHeadersPlugin` com `Headers := [rshContentTypeOptions, rshFrameOptions,
   rshReferrerPolicy]`: toda resposta passa a trazê-los. Uma rota que define o próprio
   valor mantém o dela.

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta, pois o recurso são cabeçalhos
da resposta.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
no plugin -> 200
  X-Content-Type-Options: (none)
  X-Frame-Options: (none)
  Referrer-Policy: (none)
with the plugin -> 200
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: no-referrer
```

## Depois

Guia: [Segurança](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca). Próximo: [ConcurrencyExample](../ConcurrencyExample).
