# MQTTReliabilityExample

O que cada QoS do MQTT promete e como o cliente e o broker do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`) cumprem: mensagem retida, QoS 1 e 2, sessão que sobrevive à desconexão e última vontade (*will*). O **QoS** é a garantia de entrega da mensagem: 0 pode perder, 1 entrega pelo menos uma vez (pode repetir), 2 entrega exatamente uma. Use para escolher o QoS pelo que custa perder ou repetir uma mensagem. Os três clientes do programa (publicador, assinante, sensor) vivem no mesmo processo; o broker é o do [MQTTBrokerExample](../MQTTBrokerExample/README.md).

## Passo a passo

1. **Mensagem retida.** Publicada com `retain`, o broker guarda a última de cada tópico e a entrega a quem assinar depois (`AMessage.Retain` é verdadeiro). O sensor também declara a sua última vontade (`Will`): uma mensagem que o broker publica por ele se ele sumir. No fim o programa apaga a retida (publica um conteúdo vazio com `retain`), para o broker não ficar com ela.
2. **QoS 1 e 2.** `PublishWait` espera o fim do fluxo de confirmações e devolve o código: 0 é sucesso; uma recusa levanta `ERALMQTTError`. No QoS 1 o broker confirma com um PUBACK (recebi). No QoS 2 são quatro passos, para não repetir: PUBREC (recebi), PUBREL (pode liberar), PUBCOMP (liberei).
3. **Sessão persistente.** A **sessão** é o que o broker guarda de um cliente (as assinaturas e as mensagens que chegaram enquanto ele estava fora). O assinante usa `CleanStart := False` e `SessionExpiry` (por quanto tempo o broker a guarda); sai (`Disconnect`), duas mensagens são publicadas, e ao voltar o broker entrega as duas. `ServerInfo.SessionPresent` confirma que a sessão foi reaproveitada.
4. **Última vontade.** `Disconnect($04)` avisa o broker que ele deve publicar o *will* do sensor, que o assinante recebe.

## Como rodar

Rode o [MQTTBrokerExample](../MQTTBrokerExample/README.md) antes (`RAL_MQTT_HOST`/`RAL_MQTT_PORT`, padrão `127.0.0.1:1883`). Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute.

## O que aparece na tela

```
1. Retained message: published before anyone subscribes
  ral-subscriber received estado/porta = aberta (retained)
2. QoS 1 and 2: PublishWait returns when the flow ends, and 0 is success
  QoS 1 (PUBACK), code 0
  QoS 2 (PUBREC, PUBREL, PUBCOMP), code 0
3. Persistent session: the subscriber is away while two messages are published
  ral-subscriber received fila/1 = primeira
  ral-subscriber received fila/2 = segunda
  session present: True
4. Last will: the sensor disconnects with reason 4 (the will is published)
  ral-subscriber received status/sensor = offline
```

## Depois

Guia: [Rede ruim: o que cada QoS garante](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-confiabilidade). Para um broker que exige login: [MQTTAuthExample](../MQTTAuthExample/README.md).
