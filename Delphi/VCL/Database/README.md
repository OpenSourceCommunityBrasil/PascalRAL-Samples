# Database (VCL)

O básico do DBWare: um servidor que expõe um banco SQLite por HTTP (`TRALDBModule`, o módulo que roda o SQL e devolve o resultado) e um cliente que abre uma consulta num dataset em memória e devolve as alterações com `ApplyUpdates`, como se o banco fosse local. Use como ponto de partida de um cliente gráfico que lê e grava num banco que fica atrás de um servidor. Este exemplo não tem criptografia, login, compressão nem CORS: para o corpo cifrado, veja o [CriptoPluginExample](../CriptoPluginExample).

## Passo a passo

Os passos estão numerados no fonte (`Server/<motor>/Unit1.pas` e `Client/<biblioteca>/Unit1.pas`).

**Servidor** (`Server/Indy`, `Server/mORMot2` e `Server/Sagui`: o mesmo código, só muda o motor, o componente que escuta na porta):

1. `FormCreate` cria o arquivo SQLite `banco.db` ao lado do executável, com a tabela `clientes` (`codigo`, `nome`) e três linhas, na primeira vez.
2. O `TRALDBModule` (`DBModule`) está no formulário com `Domain = '/db'`, `DatabaseLink = 'FireDAC'` e `DatabaseType = dtSQLite`; o código só diz qual é o arquivo (`Database`). Depois, `Start` abre a porta 8000.
3. **O SQL que o cliente manda é recusado (403) até o servidor dizer quais comandos rodam.** Sem `OnValidateSQL` e com `AllowAnySQL = False` (o padrão), o módulo não executa nada que venha da rede. O `OnValidateSQL` deste exemplo (`DBModuleValidateSQL`) aceita só um comando (sem `;`) que comece com `select`, `insert`, `update` ou `delete` e cite a tabela `clientes`. `AllowAnySQL = True` aceitaria qualquer SQL de qualquer cliente (inclusive `DROP TABLE`): use só num servidor em que todo mundo pode tudo, e ponha autenticação na frente.

**Cliente** (`Client/FireDAC` e `Client/Zeos`: o mesmo formulário, com o memtable de cada biblioteca):

1. *Open* põe `select * from clientes` no memtable e chama `Open`: o SQL roda no servidor e a resposta enche a grade. O tempo da chamada aparece ao lado.
2. *Apply Updates* manda ao servidor o que foi inserido, editado ou apagado na grade (`INSERT`, `UPDATE` e `DELETE` sobre `clientes`, que o `OnValidateSQL` aceita).

A ligação está no formulário (`Unit1.dfm`): `RALClient1` (`TRALClient`) conhece o servidor (`http://localhost:8000`) e usa o motor Indy; `RALDBConnection1` (`TRALDBConnection`) aponta para o módulo (`ModuleRoute = '/db'`); o memtable tem `RALConnection`, `Storage` (o formato binário em que o dataset viaja, `TRALStorageBINLink`) e `UpdateTable = 'clientes'`.

## Como rodar

Rode antes um dos servidores. Pacotes do servidor: `PascalRAL`, `RALDBPackage`, `RALDBFireDACPackage`, `RALStoragePackage` e o do motor (`IndyRAL`, `SynopseRAL` ou `SaguiRAL`). Pacotes do cliente: `PascalRAL`, `IndyRAL`, `RALDBPackage`, `RALStoragePackage` e o do memtable (`RALDBFireDACPackage` ou `RALDBZeosPackage`, com o Zeos 8 instalado). Abra o `.dproj` e execute, ou compile pela linha de comando (igual no Windows e no bash):

```
msbuild Server\Indy\DatabaseServerIndy.dproj /p:Config=Release
msbuild Client\FireDAC\DatabaseFireDACClient.dproj /p:Config=Release
```

Primeiro o servidor, depois o cliente: clique em *Open*. O SQLite do servidor é o do FireDAC, ligado ao executável (não precisa de DLL).

Os formulários só foram compilados (não foram abertos numa sessão com tela).

## O que aparece na tela

O servidor mostra uma janela com o endereço `http://localhost:8000/db`. O cliente mostra a grade com as linhas de `clientes` depois de *Open*. A conversa abaixo é a saída real de um programa de console com os mesmos componentes (servidor fpHTTP, Zeos e o memtable do Zeos), lendo, alterando e fazendo duas consultas que o servidor recusa; cada linha `server SQL` é o que chegou ao `OnValidateSQL` e a resposta dele:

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

Guia: [Banco de dados (DBWare)](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware). Para o corpo da requisição cifrado entre servidor e cliente: [CriptoPluginExample](../CriptoPluginExample). Para o pool de conexões: [DBPool](../DBPool). Versão em Lazarus: [Database](../../../Lazarus/LCL/Database).
