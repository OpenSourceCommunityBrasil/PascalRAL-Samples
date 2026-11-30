# ForwardedExample

Atrás de um NGINX, de um balanceador de nuvem ou do proxy do próprio RAL, todo pedido parece vir do proxy. O `TRALForwardedPlugin` põe em `ClientInfo.IP` o endereço do cliente que o proxy informa (em `X-Forwarded-For` ou `Forwarded`), e **só** quando o pedido vem de um proxy em que você confia. Sem ele, a lista negra, o limite de pedidos e o log julgam o proxy, não o cliente.

## Passo a passo

1. `TrustedProxies.Text := 'loopback'` diz quem é proxy confiável: endereços ou redes, um por linha (`10.0.0.0/8`; `loopback` é `127.0.0.0/8` e `::1`; `private` acrescenta as redes privadas).
2. `Forwarded.Server := Servidor` liga o plugin ao servidor; ele roda antes de qualquer outro plugin.
3. A rota `/whoami` responde `ARequest.ClientInfo.IP`. O "proxy" deste exemplo é o cliente do próprio programa, na mesma máquina (loopback), que escreve o `X-Forwarded-For` à mão. Sem o cabeçalho, o IP é o de quem conectou; com ele, vindo de um confiável, é o do cliente. A cadeia é lida **da direita**, então a parte da esquerda forjada (`1.2.3.4`) nunca é tomada pelo cliente.

## Como rodar

Pacotes: `PascalRAL`, `RALPluginForwardedPackage` e o motor (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Compile e execute; o servidor abre uma porta livre qualquer e o programa sai sozinho. Os fundamentos do servidor estão no [ConsoleApplication](../ConsoleApplication).

## O que aparece na tela

```
X-Forwarded-For:                            -> IP seen: 127.0.0.1
X-Forwarded-For: 203.0.113.9                -> IP seen: 203.0.113.9
X-Forwarded-For: 1.2.3.4, 203.0.113.9       -> IP seen: 203.0.113.9
```

## Depois

Guia: [Atrás de um proxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/atras-de-proxy). Vizinho: [ProxyExample](../ProxyExample) (o proxy reverso que reparte os pedidos entre servidores).
