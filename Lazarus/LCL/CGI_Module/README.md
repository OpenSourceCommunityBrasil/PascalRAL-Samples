# CGI_Module

**CGI** é a forma mais antiga de ligar um programa a um servidor web: o servidor (Apache, IIS) **inicia o seu programa a cada pedido**, entrega o pedido por variáveis de ambiente e pela entrada padrão, e lê a resposta pela saída padrão. Não há porta nem programa ficando no ar. Use quando a hospedagem só aceita CGI; se você controla o servidor, o [FastCGIExample](../../Console/FastCGIExample) mantém o programa vivo e é bem mais rápido. Este é o exemplo de CGI do Lazarus (o do Delphi é o [CGI](../../../Delphi/VCL/CGI)); o básico de um servidor está no [ConsoleApplication](../../Console/ConsoleApplication).

## Passo a passo

1. O motor é o componente `TRALCGIServer` (unidade `RALCGIServer`, pacote `cgiral`), colocado no módulo de dados `udm` no designer. No Delphi não existe pacote de CGI: o exemplo do Delphi usa a unidade direto.
2. Uma rota liga um caminho a um handler, como em qualquer servidor (`CreateRoute('teste', @Test)`). O handler responde com `AResponse.Answer`.
3. `Start` responde ao pedido para o qual o processo foi iniciado e volta; não há porta para escutar. Como a saída padrão é a resposta, o programa **não pode escrever nada mais no console**.

## Como rodar

Pacotes: `PascalRAL` e `cgiral`. Compile e coloque o executável na pasta de CGI do servidor (no Apache, a `cgi-bin`; no IIS, uma pasta com o mapeamento de CGI liberado). Abra `http://localhost/cgi-bin/cgi_laz/teste` no navegador.

Sem servidor web, dá para simular o pedido preenchendo as variáveis de ambiente que ele preencheria:

```
REQUEST_METHOD=GET REQUEST_URI=/cgi-bin/cgi_laz/teste PATH_INFO=/teste \
SCRIPT_NAME=/cgi-bin/cgi_laz SERVER_PROTOCOL=HTTP/1.1 REMOTE_ADDR=127.0.0.1 ./cgi_laz
```

## O que aparece na tela

A resposta CGI inteira (cabeçalhos e corpo):

```
Status: 200 OK
Content-Length: 22
Content-Type: text/plain; charset=utf-8
Server: RAL_CGILaz
Content-Disposition: inline

RAL CGI Tester Lazarus
```

## Depois

Guia: [IIS e Apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache). Exemplos vizinhos: [FastCGIExample](../../Console/FastCGIExample) e [GatewayExample](../../Console/GatewayExample).
