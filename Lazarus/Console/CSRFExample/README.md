# CSRFExample

*CSRF* (cross-site request forgery) é o ataque em que uma página maliciosa faz o navegador de um usuário logado enviar, por exemplo, um POST ao seu site: o navegador anexa os cookies sozinho e o servidor acha que o pedido é do usuário. O `TRALCSRFPlugin` (pacote `RALModuleWebPackage`) recusa com 403 todo pedido que altera estado (POST, PUT, PATCH, DELETE) e não traz o token que ele mesmo entregou, num cookie e repetido num cabeçalho ou campo de formulário; uma página de outro site não consegue ler o cookie para repetir o valor. Use em todo site de formulários que se apoia em cookie de sessão. Uma API que só recebe `Authorization: Bearer` não precisa (`SkipBearer`, padrão ligado, deixa esses pedidos passarem).

## Passo a passo

1. O plugin: `Csrf.Server := Servidor` e `Csrf.Secret`, o segredo que assina os tokens (o mesmo em todos os servidores atrás de um balanceador; vazio usa um aleatório que morre com o processo e dá 403 depois de reiniciar). O servidor mínimo está no [ConsoleApplication](../ConsoleApplication); aqui ele roda na memória (InProc) e o cliente é a sonda.
2. A rota `/form` entrega o token com `Csrf.Token(ARequest, AResponse)`: ele vai no corpo e no cookie `ral_csrf` da resposta. Numa página de verdade o modelo usa `{{{csrf_field}}}` ou `{{csrf_token}}` (veja o [WebPagesExample](../WebPagesExample)).
3. Um POST sem token: 403.
4. Um POST com o cabeçalho `X-CSRF-Token` igual ao cookie, e válido: 200. O cookie `ral_csrf` não é enviado à mão: o `TRALClient` o guardou no jar dele (`Client.Cookies`) ao receber a resposta de `/form` e o devolve sozinho. Com o cabeçalho inventado: 403.

Com `Csrf.WebModule` ligado a um `TRALWebModule` o token também fica amarrado à sessão do navegador (um token de outra sessão é recusado); este exemplo não usa sessão, então o token vale para qualquer navegador que o tenha.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebPackage` e o motor `InProcRAL` (`inprocral` no Lazarus). Compile e execute o projeto (`RALCSRFExample.dpr` no Delphi, `ralCSRFExample.lpi` no Lazarus).

## O que aparece na tela

```
POST without token -> 403
POST with the token -> 200
POST with a forged header -> 403
```

## Depois

Guia: [Proteção CSRF](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/csrf). A sessão a que o token se amarra: [WebSessionExample](../WebSessionExample); outro plugin que protege os formulários, o que examina os arquivos enviados: [UploadScanExample](../UploadScanExample).
