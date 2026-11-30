# EventBusMQTTExample

O barramento de eventos do programa (`TRALEventBus`) fala só dentro dele. Com a ponte `TRALEventBusMQTT` (pacote `RALModuleEventBusMQTTPackage`) os eventos escolhidos saem para um broker MQTT e os que chegam de lá entram como eventos: quem assina o barramento não sabe se o evento nasceu neste programa ou em outra instância. Use para espalhar um evento por várias instâncias do mesmo programa (ou por programas diferentes).

## Passo a passo

1. Um `TRALMQTTClient` conectado ao broker. Ele assina o que quer receber (`Subscriptions`), com `NoLocal` para não ouvir de volta o que ele mesmo publicou.
2. A ponte: `Bridge.Bus` e `Bridge.Client`; `OutFilters` diz o que sai do programa e `InFilters` o que entra no barramento (aqui, `orders/#` nos dois).
3. Um assinante do barramento (`Bus.Subscribe('orders/#', ...)`) imprime o evento; o código dele é igual para evento local e de fora.
4. `Bus.Publish('orders/created', ...)`: é só isso, a ponte manda para o MQTT.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleMQTTPackage`, `RALModuleEventBusPackage` e `RALModuleEventBusMQTTPackage`.

**Rode o [MQTTBrokerExample](../MQTTBrokerExample) antes** (o broker está em `RAL_MQTT_HOST`/`RAL_MQTT_PORT`, padrão `127.0.0.1:1883`; sem broker o programa avisa e sai). Depois execute este programa **duas vezes**, em dois terminais, a segunda **até 2 s depois** da primeira:

```
EventBusMQTTExample --name=a
EventBusMQTTExample --name=b
```

Cada instância conecta, espera 3 s, publica um evento e sai 2 s depois; o que uma publica a outra ouve, desde que as duas estejam no ar ao mesmo tempo: o broker não entrega o evento a quem ainda não assinou, então com mais de 2 s entre as partidas o evento se perde.

## O que aparece na tela

Instância `b` (a `a` mostra as mesmas duas linhas, na outra ordem possível):

```
[b] connected, publishing in 3 s
[b] heard orders/created: order of b
[b] heard orders/created: order of a
```

A linha "order of b" é o evento local (o `Bus.Publish` do próprio `b` chega ao assinante dele direto). "order of a" veio da outra instância: a publicou `orders/created` no broker, o broker entregou ao cliente MQTT de `b` (que assinou `orders/#`) e a ponte o repôs no barramento de `b`, onde o mesmo assinante o imprimiu.

## Depois

Guia: [Eventos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/eventos), seção "Ponte com o MQTT". O broker é o [MQTTBrokerExample](../MQTTBrokerExample) e o cliente MQTT simples, o [MQTTClientExample](../MQTTClientExample).
