# Migração de um cliente do REST DataWare para o RAL 2.0

Um cliente pequeno, escrito para o REST DataWare (RDW) 2.1: um `TRESTDWClientEvents` ligado a um
`TRESTDWIdClientPooler` (com autenticação Basic) e dois métodos, um que chama o evento `ola`
esperando a resposta e outro que chama sem esperar. A pasta `depois` é o resultado do
[migrador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/migrar-do-rdw) (`ralmigra aplicar . --backup`),
sem ajuste à mão.

| pasta | o que é |
| --- | --- |
| `antes` | o cliente no RDW 2.1 (`src/unit1.pas`, `src/unit1.lfm`) |
| `depois` | o mesmo cliente no RAL 2.0: um `TRALClient` com `BaseURL` e `TRALClientBasicAuth` |

## O que o migrador fez

- `Host`/`Port` viraram `BaseURL`, e a autenticação Basic virou um `TRALClientBasicAuth` ligado ao cliente;
- o `TRESTDWClientEvents` saiu do formulário: `SendEvent` virou `RDWSendEvent`, da unit `RALMigRDWJSON`
  que o migrador pôs no projeto; ela chama o evento pelo `TRALClient` e põe o erro na sua variável;
- os parâmetros viraram `Request.Params.AddParam(..., rpkBODY)` e as leituras depois do envio viraram
  `RDWParam(vRALResposta, 'nome')`;
- o envio sem espera virou `RDWSendEventAsync`.

O que sobra: a `WelcomeMessage` não existe no RAL; a atribuição fica desativada (entre
`{$IFDEF RALMIG_RDW}`), o resto do método continua ativo, e o relatório HTML lista o item.
O projeto de depois foi compilado e chamou um servidor também migrado pelo RAL (suíte `migracaordw`).
