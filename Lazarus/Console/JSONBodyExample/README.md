# JSONBodyExample

Corpo JSON lido como params (`TRALJSONBodyPlugin`). Um **param** é um valor nomeado do pedido (de query, cabeçalho, campo de formulário...), que o handler lê com `ParamByName`. Aqui cada membro do primeiro nível de um
objeto JSON vira um param, igual a um campo de formulário, e o handler lê sem
decodificar o JSON. O corpo inteiro continua em `Body`. Use quando
a mesma rota recebe formulário e JSON.

## Passo a passo

1. Sem o plugin, `ParamByName('name')` não existe: o corpo `{"name":"Ana"}` só está em `Body`.
2. `TRALJSONBodyPlugin` ligado ao servidor: o mesmo POST agora entrega o param `name`.

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta, pois o plugin só lê o corpo.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`. Compile e execute; não abre porta.

## O que aparece na tela

```
no plugin -> 200 hello (no name param)
with the plugin -> 200 hello Ana
```

## Depois

Guia: [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximo: [RequestLimitsExample](../RequestLimitsExample).
