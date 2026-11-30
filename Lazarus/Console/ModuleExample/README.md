# ModuleExample

Um módulo próprio: uma classe que traz as suas rotas, os seus tipos de rota e de resposta e o que roda em volta delas (antes de cada rota, quando dá erro). Use quando um conjunto de rotas se repete em vários servidores ou precisa de comportamento que o `CreateRoute` simples não dá. O básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. **Rotas do módulo:** `NewRoute` cria uma rota da classe do módulo (`RouteClass` devolve `TGreetingRoute`, que guarda um dado por rota, `Times`, e o tratador tipado `OnGreeting`); o módulo põe o tratador depois, sem passar pelo handler do núcleo. `ResponseClass` troca a resposta por uma que tem um `Answer` só do módulo.
2. **Chamar o tratador:** `ExecuteContext` recebe a rota, o pedido e a resposta do módulo e chama o `OnGreeting` com a resposta tipada; sem tratador, o `inherited` responde 404.
3. **Antes de cada rota:** `BeforeExecute` roda antes de toda rota do módulo, depois dos plugins; aqui acrescenta o cabeçalho `X-Modulo`.
4. **Erro próprio:** `HandleException` devolve `True` quando o módulo respondeu, e o servidor não responde 500; aqui vira 422 em JSON.

O módulo também sabe quando o servidor liga e desliga (`ServerActivating`, `ServerDeactivating`) e qual tipo de resposta usar por padrão (`DefaultContentType`); isso está no guia.

## Como rodar

Pacotes: `PascalRAL`, `IndyRAL` (Delphi) ou `PascalRAL`, `fphttpral` (Lazarus). Compile e execute; o servidor escuta na porta 8000 (o módulo fica em `/saudacao`) e termina com Enter.

```
curl -i http://localhost:8000/saudacao/ola/ana
curl http://localhost:8000/saudacao/falha
curl -X POST http://localhost:8000/saudacao/ola/ana
```

No Windows (PowerShell) use `curl.exe` no lugar de `curl`.

## O que aparece na tela

No programa:

```
http://localhost:8000/saudacao/ola/ana
http://localhost:8000/saudacao/falha
Enter to stop...
```

Nas chamadas (saída do Lazarus no Linux):

```
GET /saudacao/ola/ana  -> 200, X-Modulo: saudacao, "ola ana ola ana"
GET /saudacao/falha    -> 422 {"erro":"falha de proposito"}
POST /saudacao/ola/ana -> 405
```

## Depois

Guia: [Criando um módulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo). Para plugins em vez de módulos, a página [Criando um plugin](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-plugin) da wiki.
