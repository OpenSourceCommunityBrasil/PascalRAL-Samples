# DatabaseSQLDB

Cliente DBWare em Lazarus com o `TRALDBBufDataset` (pacote `RALDBSQLDBPackage`) no lugar do memtable do Zeos: é o dataset em memória do Lazarus (um `TBufDataset`) que roda o SQL no servidor e guarda o que voltou, sem precisar do Zeos no cliente. Use quando o cliente é Lazarus e você não quer depender de uma biblioteca de banco no lado dele. O servidor pode ser qualquer um do DBWare; o dataset do cliente não depende do driver do servidor.

## Passo a passo

1. **Abrir:** o botão *Open* põe o SQL em `ralmem.SQL`, chama `Open` e a resposta enche o dataset (o tempo da chamada aparece na tela).
2. **Aplicar:** o `DBNavigator` insere, edita e apaga no dataset; *ApplyUpdates* manda as mudanças de volta ao servidor.

A ligação está no formulário (`uprincipal.lfm`): `cliente` (`TRALClient`) conhece o servidor e entra com JWT; `conexao` (`TRALDBConnection`) aponta para o módulo `/db`; `ralmem` (`TRALDBBufDataset`) tem `RALConnection`, `Storage` (BIN), `UpdateTable` e `UpdateMode`.

## Como rodar

Rode antes o servidor `LCL/Database/server/fpHttp_Zeos` (porta 8000, usuário `admin`, senha `admin`, tabela `clientes`). Pacotes do cliente: `PascalRAL`, `fphttpral`, `RALDBPackage`, `RALDBSQLDBPackage`, `RALStoragePackage` e `RALPluginAuthPackage` (no Lazarus, os mesmos em minúsculas). Compile e execute; clique em *Open*.

Este exemplo só foi compilado (o formulário não foi aberto numa sessão com tela).

## O que aparece na tela

Uma grade com as linhas de `clientes`, o navegador embaixo e, ao lado do botão *Open*, o tempo da consulta.

## Depois

Guia: [Banco de dados (DBWare)](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) e [Recursos do DBWare](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware-recursos).
