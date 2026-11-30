# MQTTClientExample

Um cliente MQTT que conecta, assina um filtro, publica e recebe, com o `TRALMQTTClient` do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`). MQTT é um protocolo leve de mensagens por tópico: o cliente publica mensagens em tópicos e recebe as dos tópicos que assinou, através de um servidor chamado broker. Use quando o programa precisa falar com qualquer broker MQTT (o seu, o Mosquitto, uma nuvem de IoT).

## Passo a passo

1. **Onde está o broker e quem somos.** `BrokerURL` é o endereço do broker e aceita `mqtt://`, `mqtts://` (com TLS, a conexão cifrada), `ws://` e `wss://` (MQTT dentro de WebSocket). O exemplo lê a URL inteira de `RAL_MQTT_URL`; sem ela, monta `mqtt://` com `RAL_MQTT_HOST` e `RAL_MQTT_PORT` (padrão `127.0.0.1:1883`). `ClientID` é o nome do cliente no broker.
2. **O que fazer com uma mensagem.** `OnMessage` recebe cada mensagem (`AMessage.Topic`, `AMessage.AsString`). O cliente roda a conexão numa thread própria (uma linha de execução paralela ao programa); numa tela os eventos voltam para a thread principal, mas num console não há laço principal para isso, então `SynchronizeEvents` fica falso e o evento roda na thread do cliente.
3. **Conectar.** `Connect` espera a resposta do broker e levanta `ERALMQTTError` se não houver; o exemplo trata o erro e diz o que falta.
4. **Assinar.** `Subscribe('casa/#', mqQoS1)` pede ao broker as mensagens que casam com um **filtro** de tópicos: `#` vale para tudo abaixo de `casa/`. O **QoS** (qualidade de serviço) diz quanta garantia de entrega se quer: 0 pode perder, 1 entrega pelo menos uma vez, 2 exatamente uma (veja o [MQTTReliabilityExample](../MQTTReliabilityExample/README.md)).
5. **Publicar.** `Publish(tópico, texto, QoS)`. O broker entrega a cada assinante; a terceira mensagem (`garagem/portao`) não casa com o filtro e não volta.
6. **Sair.** `Disconnect`.

## Como rodar

Rode o [MQTTBrokerExample](../MQTTBrokerExample/README.md) antes. Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute. Sem o broker o programa avisa e termina com código 0.

## O que aparece na tela

```
Connected to mqtt://127.0.0.1:1883 as ral-client-example
Publishing three messages
  received on casa/sala/luz: ligada
  received on casa/cozinha/temperatura: 23.5
Disconnected after 2 messages
```

## Depois

Guia: [Cliente MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt). Em seguida: [MQTTReliabilityExample](../MQTTReliabilityExample/README.md) (QoS, mensagem retida, última vontade) e, no designer, [MQTTActions](../../../Delphi/VCL/MQTTActions/README.md) e [MQTTDataSet](../../../Delphi/VCL/MQTTDataSet/README.md).
