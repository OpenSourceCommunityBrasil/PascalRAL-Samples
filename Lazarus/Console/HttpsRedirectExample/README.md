# HttpsRedirectExample

Redirecionamento de HTTP para HTTPS (`TRALHttpsRedirectPlugin`): quem chega sem TLS
(a camada de criptografia do HTTPS) leva 301 (308 para métodos que não são GET/HEAD) com `Location` para o mesmo endereço
em `https`, na porta `HttpsPort`. Com `HstsMaxAge` a resposta segura leva
`Strict-Transport-Security` (HSTS), que manda o navegador usar só HTTPS com esse site pelo tempo dado. Use quando a mesma aplicação escuta nas duas portas.

## Passo a passo

1. `TRALHttpsRedirectPlugin` com `HttpsPort := 8443`. O cliente tem `MaxRedirects := 0`,
   para mostrar o 301 e o `Location` em vez de segui-lo.
2. Um proxy reverso (um servidor na frente do seu, como nginx) pode "terminar o TLS": ele recebe o HTTPS do navegador e fala HTTP puro com a aplicação, avisando o esquema original no cabeçalho `X-Forwarded-Proto`. Com `TrustForwardedProto := True` o plugin crê nesse cabeçalho: com `https` o pedido passa (200) e leva o HSTS. Aqui não há proxy: a demo simula um colocando o cabeçalho à mão no cliente.

Atenção: confiar em `X-Forwarded-Proto` só é seguro atrás de um proxy que apaga esse cabeçalho quando ele vem de fora. Sem isso, qualquer cliente o escreve e escapa do redirecionamento. Veja o `TRALForwardedPlugin` e a página [Atrás de proxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/atras-de-proxy).

O servidor é o do [ConsoleApplication](../ConsoleApplication); o motor InProc (liga cliente e servidor no mesmo processo, sem porta) basta, pois o plugin só lê o esquema e o `Host`.

## Como rodar

Pacotes: `inprocral`, `PascalRAL`, `RALPluginTrafficPackage`. Compile e execute; não abre porta.

## O que aparece na tela

```
plain http -> 301, Location: https://localhost:8443/ping?lang=en
proxy says https -> 200, HSTS: max-age=3600
```

## Depois

Guias: [Lista de plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins), [HTTPS](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/https) (como obter e ligar o certificado) e [Atrás de proxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/atras-de-proxy). Próximo: [MaintenanceExample](../MaintenanceExample).
