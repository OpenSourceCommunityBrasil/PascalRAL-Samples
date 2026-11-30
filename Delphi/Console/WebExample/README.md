# WebExample

Um site pequeno com o PascalRAL: o `TRALWebModule` serve os arquivos de uma pasta (`web`) e duas rotas decidem qual página responde. A tela inicial (`index.html`) pede usuário e senha; com `admin` e `admin`, o login leva à tela principal (`main.html`). Use quando o servidor também entrega páginas, imagens e estilos, e não só JSON.

## Passo a passo

1. Crie um `TRALWebModule` e ligue-o ao servidor (`vWeb.Server := vServer`). O servidor em si é o do [ConsoleApplication](../ConsoleApplication).
2. `DocumentRoot := 'web'` diz onde estão os arquivos do site. Um caminho relativo é lido a partir da pasta do executável: **a pasta `web` tem de ficar ao lado do programa compilado** (copie-a para lá se o compilador gerar o executável em outra pasta).
3. `RegisterWebRoutes` (unidade `src/web.routes.pas`) cria as rotas do site.
4. A rota `/` responde com o `index.html`. A rota `login` lê os campos `username` e `password` do formulário (`ARequest.ParamByName`) e responde com o `main.html` se forem `admin`/`admin`, ou com o `index.html` de novo. As duas aceitam só GET e POST (`AllowedMethods`).

Os demais arquivos de `web` também são servidos pelo módulo pelo nome (por exemplo `/main.html`), sem passar pelo login: este exemplo mostra a navegação, não um controle de acesso. Para proteger páginas, veja a autenticação no guia do módulo.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleWebPackage` e o do motor (`IndyRAL` no Delphi, `fphttpral` e `ralmodulewebpackage` no Lazarus). Compile, deixe a pasta `web` ao lado do executável e execute; ENTER encerra. Abra http://localhost:8000/ no navegador ou, de outro terminal:

```
curl -i localhost:8000/
curl -d "username=admin&password=admin" localhost:8000/login
curl -d "username=x&password=y" localhost:8000/login
```

## O que aparece na tela

No terminal do programa:

```
site running on port 8000
open http://localhost:8000/ in a browser
press ENTER to end application...
```

No navegador, a primeira resposta é a página de login (título `Login`, `text/html`). O segundo `curl` devolve a página de título `Bem Vindo` (`main.html`); o terceiro, senha errada, devolve a de login outra vez.

## Depois

Guia: [Módulo Web](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/web-module). Sessões, modelos de página e formulários protegidos por token: veja os exemplos de páginas na pasta `Console`.
