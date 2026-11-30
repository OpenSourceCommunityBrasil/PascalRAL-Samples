# MQTTSNClientExample

Um aparelho MQTT-SN com o `TRALMQTTSNClient` do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`): registra um tópico, assina e publica por UDP através de um gateway. O MQTT-SN é o MQTT para redes de sensores (UDP, pacotes pequenos, tópicos por número); o **gateway** é o tradutor que leva as mensagens ao broker. Use em sensores e redes de baixa largura de banda. Ele aponta para o gateway do [MQTTSNGatewayExample](../MQTTSNGatewayExample/README.md) na mesma máquina (`RAL_MQTTSN_HOST` e `RAL_MQTTSN_PORT`, padrão `127.0.0.1:1884`).

## Passo a passo

1. **O gateway.** `Host` e `Port` (UDP) dele, e `SNVersion` (`sv12` ou `sv20`, a versão do MQTT-SN).
2. **Conectar.** `Connect` envia o CONNECT, o pedido de abrir a sessão. O MQTT-SN tem um pedido em andamento por vez, e cada um é reenviado a cada `RetryInterval` até o gateway responder (UDP pode perder pacotes). Sem resposta o exemplo avisa e termina com código 0.
3. **Registrar o tópico.** O nome do tópico viaja uma vez; o gateway devolve um número (o *topic id*), que vai nos pacotes seguintes no lugar do nome. O número é escolhido pelo gateway: com outro gateway, ou com outros tópicos já registrados, o valor impresso muda (aqui, 1).
4. **Assinar e publicar.** `Subscribe('casa/#')` e `Publish('casa/sensor/1', '23.5')`; o gateway leva a mensagem ao broker e a devolve ao aparelho, que também assinou o filtro.

## Como rodar

Rode o [MQTTSNGatewayExample](../MQTTSNGatewayExample/README.md) antes. Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute.

## O que aparece na tela

```
Connected to the gateway 127.0.0.1:1884
Topic id of casa/sensor/1: 1
  received on casa/sensor/1: 23.5
Disconnected
```

## Depois

Guia: [MQTT-SN](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-sn). Ele cobre: `Sleep_` e `Wake` (o aparelho avisa que vai dormir, o gateway guarda as mensagens e ele as busca ao acordar), `PublishMinusOne` (QoS -1: publica sem conexão nenhuma, num tópico predefinido) e DTLS (o TLS para UDP, que cifra a conversa com o gateway).
