# ClientEnginesExample

O `TRALClient` fala com o servidor por um **motor de cliente**, escolhido em `EngineType`. Este exemplo faz o mesmo pedido por cada motor que a IDE tem e mostra o status e a versão do HTTP de cada resposta. Use-o para ver o que sua máquina oferece e para comparar os motores antes de escolher um.

## Passo a passo

1. Pergunta-se ao RAL se o motor está no programa (`GetEngineClass`, que devolve a classe do motor registrado com aquele nome); o motor existe quando a sua unit (`RALIndyClient`, `RALfpHTTPClient`...) está no `uses`. Um motor ausente é dito e o próximo roda. O `NgHttp2` é o motor de HTTP/2 (a versão nova do HTTP, que reúne várias requisições numa só conexão); ele não traz o HTTP/2 dentro: precisa da biblioteca C `libnghttp2` (`nghttp2.dll` no Windows), carregada no momento da execução; sem ela o exemplo diz isso e segue.
2. Troca-se só `EngineType` (`'Indy'`, `'netHTTP'`, `'fpHTTP'`, `'mORMot2'`, `'NgHttp2'`): é a única linha que muda de um motor para o outro.
3. Faz-se o mesmo `Get` e imprime-se `StatusCode`, `Protocol` (a versão do HTTP que a conexão combinou) e o texto da resposta. Uma falha de um motor é impressa e não derruba o programa.

Motores no Delphi: Indy, netHTTP, mORMot2 (uma biblioteca de terceiros, em Pascal, com cliente HTTP próprio; só entra se o símbolo de compilação `RAL_MORMOT2` estiver definido nas opções do projeto e a pasta `src` do mORMot2 estiver no caminho de busca), NgHttp2. No Lazarus: fpHTTP, Indy, mORMot2, NgHttp2.

## Como rodar

1. Rode antes o exemplo [ConsoleApplication](../ConsoleApplication) (ele escuta em `http://127.0.0.1:8000/teste`). Para outro alvo, defina `RAL_TARGET_URL`.
2. Pacotes: `PascalRAL`, mais os de motor `IndyRAL`, `NetHttpRAL` (Delphi) ou `fphttpral` (Lazarus), `SynopseRAL` e `NgHttp2RAL`. Compile e execute.

## O que aparece na tela

Lazarus no Linux, com o [ConsoleApplication](../ConsoleApplication) rodando (as versões dos motores variam com a sua instalação):

```
GET http://127.0.0.1:8000/teste
fpHTTP 3.2.3: 200 HTTP/1.1 "RALTeste"
Indy 10.6.3.6: 200 HTTP/1.1 "RALTeste"
mORMot2 2.4.18232: 200 HTTP/1.1 "RALTeste"
NgHttp2: failed - the connection closed
```

O `NgHttp2` só fala HTTP/2 (h2c: HTTP/2 sem TLS, em que o cliente já parte do princípio de que o servidor fala HTTP/2, sem negociar), então falha contra um servidor HTTP/1.1; para vê-lo funcionar, aponte `RAL_TARGET_URL` para um servidor HTTP/2 (o exemplo [Http2Example](../Http2Example) mostra um).

## Depois

Guias: [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente) e [qual-motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Para HTTP/2 de verdade: [Http2Example](../Http2Example).
