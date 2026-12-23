# Migração do REST DataWare para o RAL 2.0

Um servidor pequeno, escrito para o REST DataWare (RDW) 1.4, antes e depois de passar pelo
[migrador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/migrar-do-rdw).
O que importa é o projeto de **depois** compilar contra o RAL 2.0.

| pasta | o que é |
| --- | --- |
| `antes` | o servidor no RDW: `TRESTServicePooler` no formulário e um `TServerMethodDataModule` com um `TDWServerEvents` (o evento `ola`) |
| `depois` | o mesmo servidor depois de `ralmigra` (migrador de linha de comando), sem ajuste à mão |

## Como rodar a migração

Copie `antes` para outra pasta e rode, dentro dela:

```
ralmigra aplicar . --backup
```

O migrador faz, sozinho:

- o pacote do RDW sai do projeto e `pascalral` e `indyral` entram;
- `TRESTServicePooler` vira `TRALIndyServer` (`ServicePort` vira `Port`, o CORS vira um `TRALCORSPlugin`);
- `TServerMethodDataModule` vira `TDataModule`, e o `TDWServerEvents` vira rotas, criadas em
  `CriarRotasEventos`;
- a linha `ServerMethodClass := TDMMetodos` vira `TDMMetodos.LigarAoServidor(Servidor)`;
- a unit `RALMigRDW` entra no projeto: ela cria um DataModule para cada requisição, como o RDW fazia;
- o evento `ola` passa a ter a assinatura do RAL (`ARequest`/`AResponse`) e o `Result :=` vira
  `AResponse.ResponseText :=`.

## O que sobra para você (está no relatório HTML que o migrador gera)

Neste projeto, nada: `depois` é o resultado do migrador, sem ajuste à mão. O evento continua em
`/ola` e em `/Eventos/ola`.

Se um método usa algo do RDW sem equivalente no RAL, o migrador o deixa dentro de
`{$IFDEF RALMIG_RDW}` (nunca compilado), mantém uma versão vazia no lugar e lista o método no
relatório, para você reescrever.
