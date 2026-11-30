# ServiceExample

Um servidor que roda como **serviço do Windows**, **daemon do systemd** ou no console, com o mesmo executável. O `TRALServiceHost` instala, desinstala e roda o serviço, e para com calma: ao receber o pedido de parada (parar o serviço, `systemctl stop` ou Ctrl+C) ele chama `Shutdown`, os pedidos em curso terminam e quem chega depois recebe 503. O `TRALSystemLog` manda as mensagens do host para o log do sistema (Event Log no Windows, syslog ou journal no Linux).

## Passo a passo

1. `FLog.Ident := 'ralservice'` dá o nome com que as linhas aparecem no log do sistema.
2. O host recebe o nome pelo qual o sistema conhece o serviço (`ServiceName`, `DisplayName`, `Description`) e o servidor que ele executa (`Server`).
3. `OnLog := FLog.WriteText` leva as mensagens do host para o log do sistema.
4. `Run` lê o primeiro parâmetro da linha de comando e age; sem parâmetro, roda como o serviço. `StartArgs` são os argumentos com que o serviço instalado é iniciado.

## Como rodar

Pacotes: `PascalRAL`, `RALHostingPackage` e o motor (`IndyRAL` no Delphi, `fphttpral` no Lazarus). Compile e use o executável (`RALServiceExample.exe` no Delphi, `ralserviceexample` no Lazarus):

```
RALServiceExample console     (roda aqui até Ctrl+C)
RALServiceExample install     (Windows: terminal como administrador; Linux: grava a unidade .service)
RALServiceExample uninstall
```

No Linux, como serviço: `sudo ./ralserviceexample install && sudo systemctl daemon-reload && sudo systemctl start RALService`; no Windows, `RALServiceExample install` e depois `sc start RALService` (ou o gerenciador de serviços). Para testar a parada com calma, rode `console` e, em outro terminal (no Windows, use o `curl.exe` do sistema):

```
curl localhost:8000/ping
curl localhost:8000/slow      (e, em seguida, Ctrl+C no programa)
curl -i localhost:8000/ping   (logo depois do Ctrl+C)
```

## O que aparece na tela

O programa não escreve nada na tela: as mensagens vão para o log do sistema. No `curl`:

```
pong
slow one finished
HTTP/1.1 503 Service Unavailable
Status: 503 OK
Connection: close
```

O `/slow` que estava em curso termina com 200 mesmo depois do Ctrl+C; o pedido novo recebe 503.

## Depois

Guia: [Serviço e daemon](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servico). Os recursos que antes viviam neste exemplo agora têm o seu: [SchedulerExample](../SchedulerExample) (tarefas agendadas) e [ConfigExample](../ConfigExample) (configuração por arquivo, ambiente e linha de comando).
