# WebSessionExample

Uma *sessão web* guarda dados de cada visitante (quem está logado, um carrinho): o navegador leva só um cookie com o identificador e o servidor guarda os valores. No PascalRAL 2.0 quem cuida disso é o `TRALWebModule` (pacote `RALModuleWebPackage`), e a sessão pode ficar na memória do servidor (`wssMemory`, padrão), num *store* compartilhado entre servidores (`wssStore`) ou no próprio cookie, cifrada e assinada (`wssCookie`, sem estado no servidor). Use `wssStore` ou `wssCookie` quando houver mais de um servidor ou quando a sessão precisar sobreviver a uma reinicialização.

## Passo a passo

1. Onde a sessão fica: `SessionStorage`. Com `wssStore` o programa dá ao módulo um `TRALFileStore` em `SessionStore` (veja o [FileStoreExample](../FileStoreExample)); com `wssCookie` define `SessionSecret`, o segredo que cifra e assina o cookie (o mesmo em todos os servidores). O modo vem do parâmetro `--cookie`.
2. As rotas usam a sessão através do módulo; o servidor mínimo está no [ConsoleApplication](../ConsoleApplication) (aqui ele roda na memória, motor InProc, e o cliente é só a sonda).
3. `OpenSession` acha a sessão do cookie ou cria uma; `Values['nome']` lê e grava texto, `HasValue` pergunta.
4. `RegenerateSession` no login: um identificador novo mantendo o conteúdo, contra *fixação de sessão* (quando o atacante já conhece o id que a vítima vai usar).
5. `EndSession` no logout: apaga a sessão e manda o navegador largar o cookie.

A sonda não mexe em cookie: o `TRALClient` guarda o `ral_websession` de cada resposta no jar dele (`Client.Cookies`) e o devolve a cada chamada, como um navegador faz. O motor InProc não tem jar de biblioteca; o jar do próprio RAL cobre os motores que não têm (fpHTTP, InProc, mORMot2, NgHttp2), e Indy e netHTTP usam o da biblioteca. Quando a sessão é em memória o módulo limita o total em `MaxSessions` (100000): passado disso um navegador novo recebe 503 e nenhuma sessão existente cai.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `RALModuleWebPackage` e o motor `InProcRAL` (`inprocral` no Lazarus). Compile e execute o projeto (`RALWebSessionExample.dpr` no Delphi, `ralWebSessionExample.lpi` no Lazarus):

```
RALWebSessionExample
RALWebSessionExample --cookie
```

Com `wssStore` o programa cria a pasta `websessions` ao lado do executável e a esvazia no fim.

## O que aparece na tela

As duas execuções mostram o mesmo:

```
GET /me -> nobody is logged in
GET /login/ana -> logged in
GET /me -> hello, ana
GET /logout -> logged out
GET /me -> nobody is logged in
```

## Depois

Guia: [Sessões](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/sessoes). O store que guarda a sessão: [FileStoreExample](../FileStoreExample). Proteger os formulários dessa sessão: [CSRFExample](../CSRFExample). Páginas que usam a sessão: [WebPagesExample](../WebPagesExample).
