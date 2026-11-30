# DBPool (VCL)

Porte para Delphi do [DBPool do Lazarus](../../../Lazarus/LCL/DBPool). Um servidor DBWare (`TRALDBModule`, o módulo que expõe um banco de dados por HTTP) com **pool de conexões**: um conjunto de conexões abertas e reaproveitadas. Com o pool ligado, as rotas pegam uma conexão aberta e a devolvem, em vez de abrir uma por requisição. Use quando o servidor recebe muitas requisições ao banco.

## Passo a passo

1. O formulário tem um `TRALSynopseServer` (porta 8000) e um `TRALDBModule` (`Domain = '/db'`, `DatabaseLink = 'Zeos'`, PostgreSQL). O Zeos é a biblioteca de acesso a bancos que o módulo usa; é preciso a versão 8.
2. `FormCreate` preenche o banco, o servidor, o usuário e a senha. Usuário e senha ficam **só no código** (o designer não guarda nenhum dos dois), então o que você edita em `FormCreate` é o que vale. Os valores `user` e `123456` são de exemplo: troque pelos do seu banco.
3. `LibLocation` aponta a biblioteca cliente do PostgreSQL, a `libpq.dll` (a DLL que fala com o servidor do banco). O caminho é relativo à pasta do executável (`..\lib\libpq.dll`); deixe vazio se a `libpq` já está no PATH do sistema.
4. `PoolOptions.Enabled := True` e `PoolOptions.MaxSize := 20` ligam o pool com até 20 conexões; o mesmo se faz no Object Inspector. Quando as 20 estão em uso, é o **servidor** quem responde 429 (Too Many Requests) à requisição seguinte; não há código para isso no exemplo.
5. `AllowAnySQL := True` deixa rodar qualquer SQL que um cliente mande. O padrão é `False`: o módulo recusa (403) todo SQL de cliente até que o servidor diga quais rodam, em `OnValidateSQL` (veja o exemplo [Database](../Database), que aceita só a tabela `clientes`). Aqui ele fica ligado só para a demonstração; num servidor de verdade, escreva `OnValidateSQL` e ponha autenticação na frente.
6. `Start` abre o servidor.

## Como rodar

Pacotes: `PascalRAL`, `RALDBPackage`, `RALDBZeosPackage` e `SynopseRAL`; o Zeos 8 deve estar instalado. Ajuste os dados do banco em `FormCreate` e execute. Use o exemplo [Database](../Database) (cliente) para consultar `/db`.

Este exemplo só foi compilado; não foi aberto contra um PostgreSQL.

## O que aparece na tela

Uma janela com o texto de aviso; O servidor escuta em `http://localhost:8000`.

## Depois

Guia: [DBWare](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware). Versão em Lazarus: [DBPool](../../../Lazarus/LCL/DBPool).
