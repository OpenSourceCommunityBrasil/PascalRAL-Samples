# Database (LCL)

O básico do DBWare em Lazarus: um servidor que expõe um banco SQLite por HTTP (`TRALDBModule`, o módulo que roda o SQL e devolve o resultado) e um cliente que abre uma consulta num dataset em memória e devolve as alterações com `ApplyUpdates`, como se o banco fosse local. Este exemplo não tem criptografia, login, compressão, CORS nem Swagger: para o corpo cifrado, veja o [CriptoPluginExample](../CriptoPluginExample).

## Passo a passo

Os passos estão numerados no fonte (`server/<motor>/uprincipal.pas` e `client/Zeos/uprincipal.pas`).

**Servidor** (`server/fpHttp_Zeos`, `server/Indy_Zeos`, `server/mORMot2_Zeos` e `server/sagui_Zeos`: o mesmo código, só muda o motor, o componente que escuta na porta; o banco é acessado pelo Zeos):

1. `FormCreate` cria o arquivo SQLite `banco.db` ao lado do executável, com a tabela `clientes` (`codigo`, `nome`) e três linhas, na primeira vez.
2. O `TRALDBModule` (`dbmodule`) está no formulário com `Domain = '/db'`, `DatabaseLink = 'Zeos'` e `DatabaseType = dtSQLite`; o código só diz qual é o arquivo (`Database`). Depois, `Start` abre a porta 8000.
3. **O SQL que o cliente manda é recusado (403) até o servidor dizer quais comandos rodam.** Sem `OnValidateSQL` e com `AllowAnySQL = False` (o padrão), o módulo não executa nada que venha da rede. O `OnValidateSQL` deste exemplo (`dbmoduleValidateSQL`) aceita só um comando (sem `;`) que comece com `select`, `insert`, `update` ou `delete` e cite a tabela `clientes`. `AllowAnySQL = True` aceitaria qualquer SQL de qualquer cliente (inclusive `DROP TABLE`): use só num servidor em que todo mundo pode tudo, e ponha autenticação na frente.

**Cliente** (`client/Zeos`):

1. *Open* põe `select * from clientes` no memtable (`zral_mem`) e chama `Open`: o SQL roda no servidor e a resposta enche a grade. O tempo da chamada aparece ao lado.
2. *Apply Updates* manda ao servidor o que foi inserido, editado ou apagado na grade (`INSERT`, `UPDATE` e `DELETE` sobre `clientes`, que o `OnValidateSQL` aceita).

A ligação está no formulário (`uprincipal.lfm`): `cliente` (`TRALClient`) conhece o servidor (`http://localhost:8000`) e usa o motor fpHTTP; `conexao` (`TRALDBConnection`) aponta para o módulo (`ModuleRoute = '/db'`); o memtable tem `RALConnection`, `Storage` (o formato binário em que o dataset viaja, `TRALStorageBINLink`) e `UpdateTable = 'clientes'`.

## Como rodar

Rode antes um dos servidores. Pacotes do servidor: `PascalRAL`, `RALDBPackage`, `raldbzeospackage`, `RALStoragePackage`, o Zeos 8 (`zcomponent`) e o do motor (`fphttpral`, `IndyRAL`, `SynopseRAL` ou `saguiral`). Pacotes do cliente: `PascalRAL`, `fphttpral`, `RALDBPackage`, `raldbzeospackage`, `RALStoragePackage` e `zcomponent`. A biblioteca do SQLite (`sqlite3.dll` no Windows, `libsqlite3.so.0` no Linux) deve estar no sistema ou ao lado do executável. Abra o `.lpi` no Lazarus e execute, ou compile pela linha de comando:

```
lazbuild server/fpHttp_Zeos/db_server.lpi        # bash
lazbuild .\server\fpHttp_Zeos\db_server.lpi      # PowerShell
lazbuild client/Zeos/db_client.lpi
```

Primeiro o servidor, depois o cliente: clique em *Open*. Os formulários só foram compilados (não foram abertos numa sessão com tela); a conversa abaixo foi rodada num programa de console com os mesmos componentes.

## O que aparece na tela

O servidor mostra uma janela com o endereço `http://localhost:8000/db`. O cliente mostra a grade com as linhas de `clientes` depois de *Open*. Cada linha `server SQL` abaixo é o que chegou ao `OnValidateSQL` e a resposta dele (saída real de um programa de console com servidor fpHTTP, Zeos e o memtable do Zeos, lendo, alterando e fazendo duas consultas que o servidor recusa):

```
rows: 2
applied
rows after: 3
  server SQL: select * from clientes -> True
  server SQL: select * from clientes -> True
  server SQL: update clientes set nome = :nome where (codigo= :old_codigo) and (nome= :old_nome) -> True
  server SQL: insert into clientes(codigo,nome) values(:codigo,:nome) -> True
  server SQL: select * from clientes -> True
  server SQL: drop table clientes -> False
  server SQL: select * from sqlite_master -> False
```

Quando o servidor recusa o SQL, o dataset do cliente simplesmente não abre.

## Depois

Guia: [Banco de dados (DBWare)](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware). Para o corpo da requisição cifrado entre servidor e cliente: [CriptoPluginExample](../CriptoPluginExample). Para o pool de conexões: [DBPool](../DBPool). Cliente com o dataset do SQLDB: [DatabaseSQLDB](../DatabaseSQLDB). Versão em Delphi: [Database](../../../Delphi/VCL/Database).
