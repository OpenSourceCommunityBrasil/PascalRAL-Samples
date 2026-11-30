# MQTTSNGatewayExample

Um gateway MQTT-SN na frente de um broker, com o `TRALMQTTSNGateway` do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`). O MQTT-SN é uma variante do MQTT para redes de sensores: viaja em UDP (datagramas curtos, sem conexão), usa pacotes menores, troca o nome do tópico por um número e prevê aparelhos que dormem para poupar bateria, e o **gateway** é o tradutor que põe esses aparelhos dentro de um broker MQTT comum. Use quando seus aparelhos falam MQTT-SN e o resto do sistema, MQTT. Cada aparelho vira uma sessão do próprio broker.

## Passo a passo

1. **O broker** que os aparelhos alcançam (o básico está no [MQTTBrokerExample](../MQTTBrokerExample/README.md)), na porta 1883 ou `RAL_MQTT_PORT`; rode este programa no lugar dele. `OnMessage` mostra o que os aparelhos publicam.
2. **O gateway.** `Broker` liga o gateway ao broker (sobe e desce com ele); `Port` é a porta UDP (1884); `Versions` aceita o MQTT-SN 1.2 e o 2.0 juntos (o 2.0 ainda é um rascunho da OASIS, a entidade que mantém o padrão).
3. **Tópicos predefinidos.** Um tópico predefinido é um número combinado de antemão entre o aparelho e o gateway (`7=casa/porta`), para o aparelho publicar sem precisar registrar o nome. `PredefinedTopics` guarda a lista.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute e deixe aberto; em outro terminal rode o [MQTTSNClientExample](../MQTTSNClientExample/README.md). Para parar: `Ctrl+C`.

## O que aparece na tela

```
MQTT broker on port 1883, MQTT-SN gateway on UDP port 1884. Ctrl+C stops it.
message on casa/sensor/1: 23.5
```

(a segunda linha aparece quando o `MQTTSNClientExample` publica.)

## Depois

Guia: [MQTT-SN](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-sn). Em seguida: [MQTTSNClientExample](../MQTTSNClientExample/README.md) (o aparelho). O guia também fala de DTLS, o TLS para UDP, que cifra a conversa entre o aparelho e o gateway.
