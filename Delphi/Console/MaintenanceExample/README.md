# MaintenanceExample

Modo manutenção (`TRALMaintenancePlugin`): com `Active := True` toda requisição leva 503
com a `Message` e `Retry-After` (quantos segundos o cliente deve esperar), e o servidor segue de pé. Use para uma migração ou deploy sem
derrubar o processo.

O plugin também tem `AllowIPs` e `AllowPaths`, que deixam passar a equipe e a verificação de saúde (a rota que um balanceador ou monitor consulta para saber se o servidor está vivo). **Este exemplo não os usa**: com a manutenção ligada, nada passa.

## Passo a passo

1. `TRALMaintenancePlugin` com `Message` e `RetryAfter := 120`, desligado: o servidor
   responde normal (200).
2. `Active := True` em execução: 503 com `Retry-After: 120`. A `Message` vai no corpo da resposta, mas este exemplo só imprime o status e o `Retry-After`, então ela não aparece na tela.
3. `Active := False`: volta ao normal, sem reiniciar.

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta. O plugin cabe também em um
botão ou numa rota administrativa que muda `Active`.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginTrafficPackage`. Compile e execute; não abre porta.

## O que aparece na tela

```
maintenance off -> 200
maintenance on -> 503, Retry-After: 120
maintenance off again -> 200
```

## Depois

Guia: [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins). Próximo: [MethodOverrideExample](../MethodOverrideExample).
