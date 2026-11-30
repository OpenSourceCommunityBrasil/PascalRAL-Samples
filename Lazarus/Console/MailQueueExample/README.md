# MailQueueExample

Uma fila de envio com o `TRALMailQueue`. `Enqueue` guarda a mensagem e volta na hora; threads da fila entregam em segundo plano e, se o servidor estiver fora do ar, tentam de novo mais tarde. Use quando a sua aplicação não pode esperar o servidor de e-mail responder (um pedido HTTP, por exemplo) nem perder mensagens se ele cair.

## Passo a passo

1. Prepare o `TRALSMTPClient` que entregará (aqui, SMTP simples para um `TRALSMTPServer` na porta 2525 que faz o papel do destino, só para o exemplo rodar sozinho; os fundamentos do servidor estão no [MailExample](../MailExample)).
2. Ligue a fila ao cliente (`Queue.Client`) e ative-a (`Active := True`). Com `Folder` preenchido, as mensagens pendentes ficam em arquivos e sobrevivem a uma reinicialização; sem ele ficam na memória. `RetryDelay` é a espera antes de repetir uma tentativa que falhou.
3. `Enqueue` recebe um `TRALMailMessage` e devolve o número do trabalho na hora.
4. `OnDelivered` e `OnBounced` dizem o resultado de cada destinatário: entregue, ou recusado de vez pelo servidor.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleMailPackage` (que usa `RALHostingJobQueuePackage`, onde está a fila de trabalhos). Compile e execute; o programa sai sozinho.

## O que aparece na tela

```
enqueued job 363c79e3464e4f4cb6de892385a98b28
enqueued job 2ca6ad772052104192737bffe2c3ffdd
enqueued job 87d1859b64dc834693d113ffdafaab61
queue: delivered to bob@example.com
queue: delivered to bob@example.com
queue: delivered to bob@example.com
all three messages arrived
```

Os números dos trabalhos mudam a cada execução.

## Depois

Guia: [Enviar e-mail](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-envio). Exemplo anterior: [MailExample](../MailExample).
