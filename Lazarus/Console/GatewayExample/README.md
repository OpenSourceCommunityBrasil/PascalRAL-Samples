# GatewayExample

**SCGI** e **uwsgi** são mais dois protocolos em que o nginx recebe o HTTP e passa o pedido para o seu programa, uma conexão por pedido (o [FastCGIExample](../FastCGIExample) mostra o terceiro, que mantém a conexão aberta). O exemplo sobe os dois motores no mesmo programa, com as mesmas rotas: o código só muda no motor e na porta. O básico de um servidor está no [ConsoleApplication](../ConsoleApplication).

## Passo a passo

1. Cada protocolo é uma unidade: `RALSCGIServer` (`TRALSCGIServer`, pacote `SCGIRAL`) e `RALUwsgiServer` (`TRALUwsgiServer`, pacote `UwsgiRAL`).
2. Cada motor tem a sua porta: `4000` para SCGI e `3031` para uwsgi (`scgi_pass` e `uwsgi_pass` do nginx). Os dois escutam só em `127.0.0.1` e aceitam só conexões do próprio computador (o IP do cliente é palavra do servidor web); para um nginx em outra máquina use `AllowedPeers` e `IPConfig.IPv4Bind`.
3. O nginx repassa o caminho inteiro (`/scgi/ping`). `PathBase` tira o prefixo, e o pedido chega na rota `ping`.
4. `Active := True` abre as portas; `Shutdown` espera os pedidos em andamento e fecha.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage`, `SCGIRAL` e `UwsgiRAL`. Compile e execute; ENTER encerra. Configure o nginx e recarregue:

```nginx
location /scgi/ {
  include scgi_params;
  scgi_pass 127.0.0.1:4000;
  scgi_buffering off;    # para o /scgi/relogio chegar ao vivo
}
location /uwsgi/ {
  include uwsgi_params;
  uwsgi_pass 127.0.0.1:3031;
  uwsgi_buffering off;
}
```

Depois (no Windows, use o `curl.exe` do sistema):

```
curl http://localhost/scgi/ping
curl http://localhost/uwsgi/ping
curl -N http://localhost/scgi/relogio
```

`relogio` manda um evento por segundo (resposta em fluxo).

## O que aparece na tela

No terminal do programa:

```
SCGI on port 4000 (nginx: scgi_pass 127.0.0.1:4000)
uwsgi on port 3031 (nginx: uwsgi_pass 127.0.0.1:3031)
press ENTER to end application...
```

No `curl`:

```
pong from 127.0.0.1
```

Verificado aqui falando SCGI e uwsgi direto com o programa, sem nginx: `Status: 200 OK` no SCGI, `HTTP/1.1 200 OK` no uwsgi, o mesmo corpo `pong from 127.0.0.1`, e o `relogio` com cinco eventos `data: hh:nn:ss`.

## Depois

Guia: [SCGI e uwsgi](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/scgi-uwsgi). Exemplos vizinhos: [FastCGIExample](../FastCGIExample) e [ConsoleApplication](../ConsoleApplication).
