# MQTTRestExample

Publicar no MQTT por HTTP: o `TRALMQTTRestModule` (pacote `RALModuleMQTTPackage`) é um módulo, um grupo de rotas que se acrescenta a um servidor RAL, e liga esse servidor a um broker do próprio programa. Use quando um sistema que só fala HTTP (um formulário, um webhook) precisa publicar ou consultar o broker. As rotas são `POST /mqtt/publish/<tópico>`, `GET /mqtt/retained/<tópico>`, `GET /mqtt/clients` e `GET /mqtt/stats` (as estatísticas do broker, em JSON; existe, mas este exemplo não a chama).

## Passo a passo

1. **O broker** que as rotas alcançam, na porta 1883 (ou `RAL_MQTT_PORT`), como no [MQTTBrokerExample](../MQTTBrokerExample/README.md): rode este programa no lugar dele. O assinante MQTT que mostra a mensagem chegando é o próprio programa (`ral-rest-subscriber`); outro cliente, como o [MQTTClientExample](../MQTTClientExample/README.md), também pode assinar nesse broker enquanto o programa roda.
2. **O módulo.** `Domain` é o começo das rotas (`/mqtt`); `Server` é o servidor RAL e `Broker` o broker. O servidor aqui usa o motor InProc (`TRALInProcServer`), um motor que atende o cliente dentro da própria memória do programa (`inproc://mqtt`), sem rede, só para o programa se chamar sozinho; o básico de um servidor está no [ConsoleApplication](../../../Delphi/Console/ConsoleApplication/) e, trocando o motor por Indy ou fpHTTP, qualquer cliente HTTP faz o mesmo. Os plugins do servidor (módulos que ele liga para autenticar, limitar ou registrar requisições) valem para essas rotas.
3. **Publicar.** `POST /mqtt/publish/<tópico>` com o corpo como conteúdo; `qos` (a garantia de entrega, 0 a 2) e `retain` (o broker guarda a mensagem) vão na query (ou nos cabeçalhos `X-MQTT-QoS` e `X-MQTT-Retain`). Responde 204.
4. **Consultar.** `GET /mqtt/retained/<tópico>` devolve a mensagem retida (ou 404) e `GET /mqtt/clients` os clientes conectados.

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Mais o motor InProc (`inprocral` no Lazarus). Compile e execute; não precisa de mais nada.

## O que aparece na tela

```
  MQTT subscriber received casa/sala/luz = ligada
POST /mqtt/publish/casa/sala/luz -> 204
GET  /mqtt/retained/casa/sala/luz -> 200 ligada
GET  /mqtt/clients -> 200 ["ral-rest-subscriber"]
```

## Depois

Guia: [Ponte REST do MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-rest). Em seguida: [MQTTBrokerExample](../MQTTBrokerExample/README.md) e [MQTTAuthExample](../MQTTAuthExample/README.md) (quem pode publicar).
