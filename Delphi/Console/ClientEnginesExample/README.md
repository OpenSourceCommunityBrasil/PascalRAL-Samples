# ClientEnginesExample

O `TRALClient` fala com o servidor por um **motor de cliente**, escolhido em `EngineType`. Este exemplo faz o mesmo pedido por cada motor que a IDE tem e mostra o status e a versão do HTTP de cada resposta. Use-o para ver o que sua máquina oferece e para comparar os motores antes de escolher um.

## Passo a passo

1. Pergunta-se ao RAL se o motor está no programa (`GetEngineClass`); o motor existe quando a sua unit (`RALIndyClient`, `RALfpHTTPClient`...) está no `uses`. Um motor ausente é dito e o próximo roda. O `NgHttp2` ainda precisa da biblioteca `libnghttp2` no momento da execução; sem ela o exemplo diz isso e segue.
2. Troca-se só `EngineType` (`'Indy'`, `'netHTTP'`, `'fpHTTP'`, `'mORMot2'`, `'NgHttp2'`): é a única linha que muda de um motor para o outro.
3. Faz-se o mesmo `Get` e imprime-se `StatusCode`, `Protocol` (a versão do HTTP que a conexão combinou) e o texto da resposta. Uma falha de um motor é impressa e não derruba o programa.

Motores no Delphi: Indy, netHTTP, mORMot2 (só com o símbolo `RAL_MORMOT2` definido e a pasta `src` do mORMot2 no caminho de busca), NgHttp2. No Lazarus: fpHTTP, Indy, mORMot2, NgHttp2.

## Como rodar

1. Rode antes o exemplo `ConsoleApplication` (ele escuta em `http://127.0.0.1:8000/teste`). Para outro alvo, defina `RAL_TARGET_URL`.
2. Pacotes: `PascalRAL`, mais os de motor `IndyRAL`, `NetHttpRAL` (Delphi) ou `fphttpral` (Lazarus), `SynopseRAL` e `NgHttp2RAL`. Compile e execute.

## O que aparece na tela

Lazarus no Linux, com o `ConsoleApplication` rodando:

```
GET http://127.0.0.1:8000/teste
fpHTTP 3.2.3: 200 HTTP/1.1 "RALTeste"
Indy 10.6.3.6: 200 HTTP/1.1 "RALTeste"
mORMot2 2.4.18232: 200 HTTP/1.1 "RALTeste"
NgHttp2: failed - the connection closed
```

O `NgHttp2` só fala HTTP/2 (h2c, sem negociação), então falha contra um servidor HTTP/1.1; para vê-lo funcionar, aponte `RAL_TARGET_URL` para um servidor HTTP/2 (o exemplo `Http2Example` mostra um).

## Depois

Guias: [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente) e [qual-motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor). Para HTTP/2 de verdade: `Http2Example`.
