# MQTTBrokerExample

Um broker MQTT dentro de um programa de console, com o `TRALMQTTBroker` do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`). MQTT é um protocolo leve de mensagens por tópico: quem publica manda a mensagem a um tópico (`casa/sala/luz`) e o **broker** é o servidor que a entrega a quem assinou esse tópico. Use este quando quiser um broker seu, para testes ou embutido no sistema, em vez de instalar o Mosquitto; é também o servidor que os outros exemplos de MQTT esperam encontrar. O broker fala MQTT 3.1.1 e 5.0.

## Passo a passo

1. **Criar o broker.** O `TRALMQTTBroker` é um componente do RAL; num programa de console, em vez de soltá-lo num formulário, cria-se o objeto no código (`TRALMQTTBroker.Create(nil)`). `Port` é a porta MQTT: 1883, ou o que estiver em `RAL_MQTT_PORT`.
2. **Quem pode entrar.** `AllowAnonymous` (aceitar quem não se identifica) é falso por padrão, como no Mosquitto 2; aqui liga-se só para testar (o [MQTTAuthExample](../MQTTAuthExample/README.md) mostra usuários e senhas). `SessionStore := mskMemory` guarda as sessões só na memória, nada em disco.
3. **Eventos.** `OnConnect` é chamado antes de aceitar o cliente (`AReasonCode` 0 deixa entrar) e `OnMessage` ouve toda mensagem que passa pelo broker.
4. **Ligar.** `Active := True` abre a porta; o programa fica rodando até `Ctrl+C`.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute; deixe-o aberto e rode, em outro terminal, o [MQTTClientExample](../MQTTClientExample/README.md).

## O que aparece na tela

```
MQTT broker listening on port 1883. Ctrl+C stops it.
client connected: ral-client-example (MQTT 5.0)
message on casa/sala/luz: ligada
message on casa/cozinha/temperatura: 23.5
message on garagem/portao: aberto
```

(as quatro últimas linhas aparecem quando o `MQTTClientExample` roda.)

## Depois

Guia: [Broker MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/broker-mqtt). Em seguida: [MQTTClientExample](../MQTTClientExample/README.md) (o cliente), [MQTTAuthExample](../MQTTAuthExample/README.md) (quem pode entrar) e [MQTTReliabilityExample](../MQTTReliabilityExample/README.md) (o que cada QoS garante).
