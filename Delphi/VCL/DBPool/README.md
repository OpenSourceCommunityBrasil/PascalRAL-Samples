# DBPool (VCL)

Porte para Delphi do `Lazarus/LCL/DBPool`: um servidor DBWare (`TRALDBModule`) com **pool de conexões**. Com o pool ligado, as rotas pegam uma conexão aberta e a devolvem, em vez de abrir uma por requisição. Use quando o servidor recebe muitas requisições ao banco.

## Passo a passo

1. O formulário tem um `TRALSynopseServer` (porta 8000) e um `TRALDBModule` (`Domain = '/db'`, `DatabaseLink = 'Zeos'`, PostgreSQL).
2. `FormCreate` preenche o banco, o servidor, o usuário e a senha, e a biblioteca do cliente (`libpq`).
3. `PoolOptions.Enabled := True` e `PoolOptions.MaxSize := 20` ligam o pool com até 20 conexões; o mesmo se faz no Object Inspector. Um pool esgotado responde 429.
4. `Start` abre o servidor.

## Como rodar

Pacotes: `PascalRAL`, `RALDBPackage`, `RALDBZeosPackage` e `SynopseRAL`; o Zeos 8 deve estar instalado. Ajuste os dados do banco em `FormCreate` e execute. Use o exemplo `Database` (cliente) para consultar `/db`.

Este exemplo só foi compilado (Delphi 13); não foi aberto contra um PostgreSQL.

## O que aparece na tela

Uma janela com o texto de aviso; o servidor escuta em `http://localhost:8000`.

## Depois

Guia: [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware). Versão em Lazarus: `Lazarus/LCL/DBPool`.
