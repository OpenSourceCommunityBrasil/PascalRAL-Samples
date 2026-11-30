# MQTTAuthExample

Quem pode entrar num broker MQTT do PascalRAL 2.0 (pacote `RALModuleMQTTPackage`): um broker com um usuário e três clientes, dois que entram (senha simples e SCRAM) e um recusado. Use quando o broker não pode ficar aberto a qualquer um. O broker roda dentro do programa, na porta 1885 (ou `RAL_MQTT_PORT`; os clientes usam a mesma porta do broker), para não bater com o [MQTTBrokerExample](../MQTTBrokerExample/README.md) na 1883.

## Passo a passo

1. **O broker.** `AllowAnonymous` é falso (padrão): só entra quem está em `Users` (`nome=senha`). `AuthMethods` com `SCRAM-SHA-256` liga o login do MQTT 5.0 para o mesmo usuário. SCRAM é um método em que o cliente prova que sabe a senha sem enviá-la pela rede.
2. **Usuário e senha no CONNECT.** O CONNECT é o primeiro pacote que o cliente manda ao broker. Um `TRALMQTTBasicAuth` ligado em `Authentication` do cliente põe nele o usuário e a senha.
3. **SCRAM.** `TRALMQTTSCRAMAuth`: o cliente e o broker trocam desafios e provas, e a senha nunca viaja.
4. **Senha errada.** O `Connect` levanta `ERALMQTTError` com o motivo que o broker deu (*Bad User Name or Password*).

## Como rodar

Pacotes: `PascalRAL`, `RALNetPackage` e `RALModuleMQTTPackage` (no Lazarus: `pascalral`, `ralnetpackage` e `ralmodulemqttpackage`). Compile e execute; não precisa de mais nada.

## O que aparece na tela

```
Broker with one user on port 1885
  Basic with the right password: accepted
  SCRAM-SHA-256: accepted
  Basic with a wrong password: refused (The broker refused the connection: Bad User Name or Password)
```

## Depois

Guia: [Segurança no MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-seguranca): TLS (cifrar a conexão), pins (fixar a impressão digital do certificado do broker), tokens JWT (um login assinado, vindo de um servidor de autenticação) e `Permissions` (o que cada usuário lê e escreve, por tópico). O broker é um `TRALServer`, o servidor-base do RAL, então os plugins de autenticação e de proteção do RAL (módulos que o servidor liga para conferir logins e barrar abusos) também valem para o CONNECT.
