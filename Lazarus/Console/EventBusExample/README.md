# EventBusExample

O **barramento de eventos** deixa uma parte do programa publicar "aconteceu isto" num tópico e outras partes reagirem, sem que uma conheça a outra. Os tópicos são como os do MQTT: níveis separados por `/`; `+` vale exatamente um nível e `#` vale o resto. Use para desacoplar (um pedido criado avisa a nota fiscal e o estoque sem a rota saber que eles existem). Não precisa de servidor: o barramento vive no processo.

## Passo a passo

1. `Subscribe('order/#', Invoice)` assina um filtro (`order` e tudo abaixo dele) e devolve um número; `Subscribe('order/+/shipped', Stock)` assina só um nível no meio.
2. `Publish('order/created', '{"id":1}')` publica e devolve para quantos assinantes o evento foi. Quem não casa com nenhum filtro (`customer/created`) recebe 0.
3. `Unsubscribe(Numero)` cancela uma assinatura.
4. `Delivery := edSync` (padrão) roda os handlers antes de `Publish` voltar; `edAsync` roda em threads do próprio barramento, cada assinante recebendo seus eventos na ordem em que foram publicados. `WaitIdle` espera a fila esvaziar.

## Como rodar

Pacotes: `PascalRAL` e `RALModuleEventBusPackage`. Compile e execute.

## O que aparece na tela

```
  invoice heard order/created: {"id":1}
publish order/created -> 1
  invoice heard order/7/shipped: {"id":7}
  stock heard order/7/shipped: {"id":7}
publish order/7/shipped -> 2
publish customer/created -> 0
after Unsubscribe: order/created -> 0
published; the handler runs on its own thread
  invoice heard order/created: {"id":2}
```

Na parte assíncrona, a linha "published" e a do handler podem trocar de ordem.

## Depois

Guia: [Barramento de eventos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/eventos). Vizinhos: [ServiceContainerExample](../ServiceContainerExample) (o contêiner de serviços) e [EventBusMQTTExample](../EventBusMQTTExample) (o mesmo barramento levado a outros processos pelo MQTT).
