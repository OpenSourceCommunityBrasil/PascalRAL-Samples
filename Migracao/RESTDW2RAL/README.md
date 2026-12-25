# Migração do RESTDW2RAL para só o RAL 2.0

Um servidor pequeno que usa o
[RESTDW2RAL](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins) (os nomes do
REST DataWare em cima do RAL), antes e depois de passar pelo
[migrador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/migrar-do-rdw).

| pasta | o que é |
| --- | --- |
| `antes` | `TRALIndyServer` com um `TRALRESTDWModule`, e um DataModule com um `TRALRESTDWServerEvents` (o evento `ola`) |
| `depois` | o mesmo servidor depois de `ralmigra`, sem ajuste à mão: só o RAL |

## Como rodar a migração

Copie `antes` para outra pasta e rode, dentro dela:

```
ralmigra aplicar . --backup
```

O migrador faz, sozinho:

- o pacote `RALRESTDW` sai do projeto;
- o `TRALRESTDWModule` vira `TDMMetodos.LigarAoServidor(Servidor)`, no `Loaded` do formulário;
- o `TRALRESTDWServerEvents` vira rotas do RAL, criadas em `CriarRotasEventos`;
- o evento `ola` passa a ter a assinatura do RAL (`ARequest`/`AResponse`);
- a unit `RALMigRDW` entra no projeto: ela cria um DataModule para cada requisição.

O evento continua em `/ola`. Para conferir, ligue o servidor e abra
`http://localhost:8082/ola?nome=Ana`.
