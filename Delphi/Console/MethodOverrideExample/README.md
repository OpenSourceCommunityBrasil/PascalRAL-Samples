# MethodOverrideExample

`X-HTTP-Method-Override` (`TRALMethodOverridePlugin`): para clientes que só enviam GET e
POST (formulário, proxy antigo). Um POST com esse cabeçalho vira o método
dito antes de a rota ser escolhida; só os métodos da lista `Methods` são aceitos. O plugin também aceita o mesmo pedido pela query `?_method=DELETE`, mas este exemplo mostra só o cabeçalho.

## Passo a passo

1. A rota `item` só aceita DELETE. Sem o plugin, o POST com o cabeçalho leva 405 (método não permitido).
2. `TRALMethodOverridePlugin` com `Methods := [amPUT, amPATCH, amDELETE]` (`amPUT`, `amPATCH` e `amDELETE` são os métodos HTTP PUT, PATCH e DELETE que o plugin pode impor): o mesmo POST
   vira DELETE e a rota responde (200).

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginTrafficPackage`. Compile e execute; não abre porta.

## O que aparece na tela

```
POST with the header, no plugin -> 405
POST with the header, with the plugin -> 200
```

## Depois

Guia: [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Os outros exemplos de plugins de tráfego: [IPListExample](../IPListExample).
