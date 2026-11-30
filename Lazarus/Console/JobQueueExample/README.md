# JobQueueExample

Uma **fila de jobs persistente**: cada job é um arquivo na pasta `jobs` ao lado do executável, então, se o processo cair, os jobs que esperavam (e as tentativas já feitas) continuam lá quando a fila é criada de novo sobre a mesma pasta. A entrega é **pelo menos uma vez**: um handler que não pode repetir confere `AJob.Id`. Use para trabalho que precisa sobreviver a um reinício e ser tentado de novo (envio de e-mail, chamada a um serviço instável).

## Passo a passo

1. Crie a fila com a pasta, 2 trabalhadores (`Workers`), 4 tentativas no máximo (`MaxAttempts`) e 500 ms de espera entre tentativas (`RetryDelay`).
2. `Handlers.AddHandler('email', Email)` registra um handler por tipo de job. Aqui: `email` (sempre funciona), `unstable` (falha nas tentativas 1 e 2, passa na 3: a exceção agenda a nova tentativa) e `permanent` (`GiveUp` manda direto para os jobs mortos, sem novas tentativas).
3. `OnJobDone`, `OnJobFailed` e `OnJobDead` avisam o resultado. Eles rodam nas threads de trabalho, por isso a saída passa por uma seção crítica.
4. `Enqueue(tipo, dados)` põe um job na fila, mesmo com a fila parada; o terceiro argumento é um atraso em milissegundos e `EnqueueAt` aceita uma data e hora.
5. `Active := True` liga os trabalhadores; o programa espera não restar job pronto nem em execução.
6. Os jobs mortos ficam para inspeção (`Requeue`/`RequeueAll` tentam de novo); `PurgeDead` os apaga.

## Como rodar

Pacotes: `PascalRAL` e `RALHostingJobQueuePackage`. Compile e execute; o programa sai sozinho em poucos segundos e apaga os jobs mortos ao terminar. A ordem das linhas pode variar, porque há dois trabalhadores.

## O que aparece na tela

```
[email] sending to ana@example.com
  -> done: email (attempts: 1)
[unstable] attempt 1
[permanent] attempt 1
  -> failed: unstable, will retry: True, error "server unavailable"
  -> dead: permanent
[unstable] attempt 2
  -> failed: unstable, will retry: True, error "server unavailable"
[email] sending to bia@example.com
  -> done: email (attempts: 1)
[unstable] attempt 3
  -> done: unstable (attempts: 3)
[email] sending to caio@example.com
  -> done: email (attempts: 1)
queue empty; dead jobs: 1
```

## Depois

Guia: [Fila de jobs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fila-de-jobs). Para tarefas que só dependem do relógio e não precisam sobreviver a um reinício, veja o [SchedulerExample](../SchedulerExample).
