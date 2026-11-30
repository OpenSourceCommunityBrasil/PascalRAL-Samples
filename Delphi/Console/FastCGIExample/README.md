# FastCGIExample

**FastCGI** é um protocolo em que um servidor web (nginx, Apache) recebe o HTTP e repassa os pedidos da API para o seu programa, por uma conexão que fica aberta entre um pedido e outro. O servidor web cuida de HTTPS, arquivos e HTTP/2; o seu programa só responde às rotas. Use quando já existe um nginx ou Apache na frente e você não quer expor o programa diretamente. Os dois outros protocolos do mesmo tipo estão no [GatewayExample](../GatewayExample). O básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. O motor é a unidade `RALFastCGIServer` (pacote `FastCGIRAL`); `TRALFastCGIServer` é o servidor, no lugar do Indy ou do fpHTTP. As rotas e os handlers são os de sempre.
2. `Port` é a porta onde o servidor web se conecta (`fastcgi_pass 127.0.0.1:9000`). Por segurança o motor escuta só em `127.0.0.1` e aceita só conexões do próprio computador: o IP do cliente e o HTTPS chegam como palavra do servidor web, então só ele pode falar com o programa.
3. Se o servidor web está em outra máquina, diga quem pode conectar com `AllowedPeers.Add('10.0.0.5')` e troque o endereço de escuta em `IPConfig.IPv4Bind`. O exemplo deixa essa linha comentada.
4. `Active := True` abre a porta. `Shutdown(10000)` espera os pedidos em andamento (até 10 s) e fecha.

A rota `api/relogio` manda um evento por segundo (SSE, resposta em fluxo): com `fastcgi_buffering off` o nginx entrega cada evento na hora.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `FastCGIRAL`. Compile e execute; ENTER encerra. Configure o nginx e recarregue:

```nginx
location /api/ {
  include fastcgi_params;
  fastcgi_param REQUEST_URI $request_uri;
  fastcgi_pass 127.0.0.1:9000;
  fastcgi_keep_conn on;      # a mesma conexão para vários pedidos
  fastcgi_buffering off;     # a resposta em fluxo chega ao vivo
}
```

Depois, no terminal (no Windows, use o `curl.exe` do sistema):

```
curl http://localhost/api/ping
curl -N http://localhost/api/relogio
```

No Apache 2.4: `ProxyPass "/api/" "fcgi://127.0.0.1:9000/api/" enablereuse=on`. O FastCGI do IIS só fala com processos que ele mesmo inicia, por pipe, não por porta: no IIS use a ISAPI.

## O que aparece na tela

No terminal do programa:

```
FastCGI on port 9000; nginx: fastcgi_pass 127.0.0.1:9000
press ENTER to end application...
```

No `curl` (os horários mudam):

```
pong from 127.0.0.1

data: 03:31:17

data: 03:31:18
...
```

Verificado aqui falando FastCGI direto com o programa, sem nginx: as respostas vieram com `Status: 200 OK`, que o servidor web transforma em HTTP.

## Depois

Guia: [FastCGI](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fastcgi). Exemplos vizinhos: [GatewayExample](../GatewayExample) (SCGI e uwsgi) e [ConsoleApplication](../ConsoleApplication).
