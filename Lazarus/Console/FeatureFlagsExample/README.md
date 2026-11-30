# FeatureFlagsExample

Uma **feature flag** é uma chave que liga ou desliga um recurso sem recompilar nem reiniciar: o recurso novo vai para 30% dos usuários, ou só para quem você escolher, ou fica escondido até o dia certo. Aqui as flags protegem uma rota (desligada, ela responde 404) e vêm de um arquivo que o programa reescreve. O servidor roda sobre o motor **InProc** (sem abrir porta); o básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte.

1. As flags vêm de um arquivo (`flags.json`), lido pelo `TRALConfig` (configuração externa: arquivo, variáveis de ambiente, linha de comando).
2. `FFlags.Config` liga as flags a essa configuração, e `ReloadInterval := 100` relê o arquivo quando ele muda (verificação a cada 100 ms, no máximo).
3. Uma flag feita em código, `checkout-novo`: ligada para 30% dos usuários (sempre os mesmos) e para `ana`.
4. `IsEnabled('checkout-novo', usuario)` pergunta se a flag vale para um usuário.
5. `FFlags.Server` liga as flags ao servidor: a flag `relatorio` tem `Paths` e, enquanto está desligada, o caminho `/relatorio` responde 404.
6. O programa reescreve o arquivo ligando `relatorio` e, sem reiniciar, a mesma rota passa a responder 200.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL`, `RALHostingPackage` e `RALPluginFeatureFlagsPackage`. Compile `RALFeatureFlagsExample.dpr` (Delphi) ou `ralFeatureFlagsExample.lpi` (Lazarus) e execute. O programa cria e apaga `flags.json` ao lado do executável.

## O que aparece na tela

```
checkout-novo (30%) is on for: cliente4 cliente5 cliente10 cliente13 cliente15
and for ana: TRUE
GET /relatorio with the flag off: 404
GET /relatorio after the file changed: 200
```

## Depois

Guia: [Feature flags](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/feature-flags).
