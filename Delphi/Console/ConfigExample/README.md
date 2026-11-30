# ConfigExample

Configuração externa: o `TRALConfig` junta, em camadas, os **padrões** do programa, um **arquivo** (`.json`, `.ini` ou `.env`), as **variáveis de ambiente** e a **linha de comando**; a camada de baixo vence. Depois aplica as chaves nas propriedades publicadas de um componente (a porta do servidor, por exemplo). Use quando o mesmo executável roda em máquinas diferentes sem recompilar.

## Passo a passo

1. `SetDefault('Server.Port', '8000')` põe um valor padrão: a camada mais fraca.
2. `FileName` aponta o arquivo e `Load` lê tudo. O programa escreve um `config.json` na pasta atual só para o exemplo (e apaga no fim). A variável de ambiente `RAL_SERVER__PORT` vale `Server.Port` (dois sublinhados viram ponto), e `--Server.Port=9091` na linha de comando vence todas.
3. `Get` lê uma chave; `SourceOf` diz de que camada veio o valor.
4. `SafeValue` devolve `***` para chaves que parecem segredo (`Password`, `Secret`, `Token`, terminadas em `Key`): use-o ao mostrar a configuração num log.
5. `Bind(Servidor, 'Server')` aplica as chaves `Server.*` às propriedades publicadas do componente: depois dele, `Servidor.Port` é a porta configurada.

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL` e `RALHostingPackage`. Compile e execute. Para ver as camadas, rode de novo mudando o ambiente e a linha de comando (no Windows, `set RAL_SERVER__PORT=9090` antes de rodar):

```
./ralconfigexample
RAL_SERVER__PORT=9090 ./ralconfigexample
RAL_SERVER__PORT=9090 ./ralconfigexample --Server.Port=9091
```

## O que aparece na tela

Primeira execução (arquivo e padrões):

```
Server.Port  = 8080       from csFile
Db.Host      = localhost  from csFile
Db.Port      = 5432       from csDefault
Db.Password  = ***        from csFile
FServer.Port after Bind: 8080
```

Com `RAL_SERVER__PORT=9090` a primeira linha vira `Server.Port  = 9090       from csEnvironment`; com `--Server.Port=9091` também, `from csCommandLine`, e `FServer.Port after Bind: 9091`.

## Depois

Guia: [Configuração externa](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/configuracao). Exemplos vizinhos: [ServiceExample](../ServiceExample) (o servidor como serviço) e [FeatureFlagsExample](../FeatureFlagsExample) (flags lidas de um arquivo).
