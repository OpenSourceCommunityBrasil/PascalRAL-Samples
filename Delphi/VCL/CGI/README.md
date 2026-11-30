# CGI (Delphi)

**CGI** é a forma mais antiga de ligar um programa a um servidor web: o servidor (IIS, Apache) **inicia o seu programa a cada pedido**, entrega o pedido por variáveis de ambiente e pela entrada padrão, e lê a resposta pela saída padrão. Não há porta nem programa ficando no ar. Use quando a hospedagem só aceita CGI; se você controla o servidor, o [FastCGIExample](../../Console/FastCGIExample) mantém o programa vivo e é bem mais rápido. Este é o exemplo de CGI do Delphi (o do Lazarus é o [CGI_Module](../../../Lazarus/LCL/CGI_Module)); o básico de um servidor está no [ConsoleApplication](../../Console/ConsoleApplication).

## Passo a passo

1. O motor é a unidade `RALCGIServer`. O Delphi não tem pacote de CGI (a unidade `Web.CGIApp` não pode ir num pacote), então o programa usa a unidade direto, sem componente.
2. Uma rota liga um caminho a um handler, como em qualquer servidor (`CreateRoute('teste', Test)`). O handler responde com `AResponse.Answer`.
3. `Start` responde ao pedido para o qual o processo foi iniciado e volta; não há porta para escutar. Como a saída padrão é a resposta, o programa **não pode escrever nada mais no console**.

## Como rodar

Sem pacotes (só o código do RAL no caminho de busca). Compile o `.exe` e coloque-o na pasta de CGI do servidor (no IIS, uma pasta com o mapeamento de CGI liberado, em *ISAPI and CGI Restrictions*; no Apache, a `cgi-bin`). Abra `http://localhost/cgi-bin/cgi_ral.exe/teste` no navegador.

Sem servidor web, dá para simular o pedido preenchendo as variáveis de ambiente que ele preencheria (PowerShell):

```
$env:REQUEST_METHOD="GET"; $env:PATH_INFO="/teste"; $env:SCRIPT_NAME="/cgi-bin/cgi_ral.exe"
$env:REQUEST_URI="/cgi-bin/cgi_ral.exe/teste"; $env:SERVER_PROTOCOL="HTTP/1.1"; $env:REMOTE_ADDR="127.0.0.1"
.\cgi_ral.exe
```

## O que aparece na tela

A resposta CGI inteira (cabeçalhos e corpo). Esta saída é a do mesmo programa feito no Lazarus (exemplo [CGI_Module](../../../Lazarus/LCL/CGI_Module)); o Delphi só mudou aqui o texto do corpo (`RAL CGI Tester Delphi`) e não foi rodado:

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
