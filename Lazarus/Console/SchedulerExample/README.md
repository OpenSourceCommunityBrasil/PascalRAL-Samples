# SchedulerExample

Tarefas agendadas dentro do servidor ou do programa: o `TRALScheduler` roda **jobs** (tarefas) por expressão **cron** (o formato de agenda do Unix, como `*/15 * * * *`) ou a cada N milissegundos, cada execução na sua própria thread. Use para limpezas periódicas, relatórios, renovação de cache. Aqui ele roda sozinho (`Active := True`); ligado a um servidor (`Scheduler.Server := Servidor`) ele começaria e pararia junto com ele.

## Passo a passo

1. `Jobs.AddInterval('pulse', 1500, Pulse)` cria um job a cada 1500 ms; `RunOnStart := True` faz rodar também assim que o agendador começa.
2. `Jobs.AddJob('even', '*/2 * * * * *', Even)` cria um job por cron: 5 campos (minuto, hora, dia, mês, dia da semana) ou 6 com os segundos na frente. `TRALCronExpression.IsValid` só confere a expressão.
3. Um job que levanta exceção não derruba nada: `OnError` é chamado (na thread do job) e os outros seguem.
4. `Active := True` liga; `Active := False` espera as execuções em curso terminarem. Depois, `RunCount` diz quantas vezes cada job rodou.

## Como rodar

Pacotes: `PascalRAL` e `RALHostingPackage`. Compile e execute; o programa sai sozinho depois de uns 5 segundos.

## O que aparece na tela

A ordem das linhas que caem no mesmo segundo pode variar:

```
cron "*/2 * * * * *" is valid: True
pulse (run 1)
cron job ran
pulse (run 2)
cron job ran
pulse (run 3)
error in report: the report failed
cron job ran
pulse (run 4)
pulse ran 4 times
```

## Depois

Guia: [Agendador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/agendador). Para trabalho que precisa sobreviver a um reinício e ser tentado de novo, veja o [JobQueueExample](../JobQueueExample); para rodar o servidor como serviço, o [ServiceExample](../ServiceExample).
