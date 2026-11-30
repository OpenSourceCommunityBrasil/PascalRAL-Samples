# WebSocketProxyExample

Um cliente WebSocket (`TRALWebSocketClient`, uma conexão que fica aberta nos dois sentidos) que sai por um proxy (um servidor intermediário pelo qual a rede obriga a passar): HTTP (`CONNECT`, o pedido que manda o proxy abrir um túnel até o destino) ou SOCKS5 (outro protocolo de proxy, que repassa qualquer conexão TCP), com ou sem usuário e senha. Use quando a rede só deixa a aplicação chegar ao servidor por um proxy.

## Passo a passo

1. Diga onde está o proxy: `Client.Proxy` é um `TRALSocketProxy` (`RALSocketProxy`) com `Kind` (`mpkHTTP` ou `mpkSOCKS5`), `Host`, `Port` e, se ele pedir, `UserName` e `Password`. O exemplo lê tudo de `RAL_PROXY`.
2. Defina `URL` e chame `Connect`: a conexão vai ao proxy, que abre o túnel até o servidor; depois vem o handshake do WebSocket de sempre. `Send` e `OnMessage` não mudam.

Sem `RAL_PROXY` o exemplo diz o que falta e termina com código 0.

## Como rodar

1. Rode antes o exemplo [WebSocketExample](../WebSocketExample) (servidor em `ws://127.0.0.1:8090/ws/echo`); outro servidor vai em `RAL_WS_URL`.
2. Se você não tem um proxy para testar, suba um local: `squid` (proxy HTTP, porta 3128) ou, para SOCKS5, `ssh -D 1080 localhost` (o SSH vira um proxy SOCKS5 na porta 1080). Defina `RAL_PROXY`, por exemplo `http://127.0.0.1:3128`, `http://usuario:senha@proxy:3128` ou `socks5://127.0.0.1:1080`.
3. Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleWebSocketPackage` (`ralnetpackage` e `ralmodulewebsocketpackage` no Lazarus). Compile e execute.

## O que aparece na tela

Sem proxy:

```
RAL_PROXY is not set (http://host:port or socks5://host:port): nothing to do.
```

Com `RAL_PROXY=http://127.0.0.1:3128` (um proxy CONNECT de teste, que registrou `CONNECT 127.0.0.1:8090 HTTP/1.1`) e um servidor de eco:

```
connecting to ws://127.0.0.1:8090/ws/echo through http://127.0.0.1:3128
connected
received: hello through the proxy
```

## Depois

Guia: [websocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/websocket) (seção do cliente).
