# MQTTActions

Um formulário (VCL no Delphi, LCL no Lazarus) em que o cliente MQTT e os botões são ligados só no Object Inspector (a janela de propriedades da IDE), sem código: o `TRALMQTTClient` e as ações `TRALMQTTConnect`, `TRALMQTTDisconnect` e `TRALMQTTPublish` (pacote `RALModuleMQTTPackage`). Uma ação é um comando reaproveitável de um `TActionList`: o botão aponta para ela e herda o texto e o estado (habilitado ou não). Use quando a tela só precisa conectar, publicar mensagens fixas e mostrar o que chega. As ações existem no Lazarus e no Delphi XE3 ou mais novo.

## Passo a passo

1. **O cliente.** No `Client1`: `BrokerURL` (`mqtt://127.0.0.1:1883`; troque pelo seu broker), `ClientID`, `CleanStart` e `SessionStore`. Em `Subscriptions` há um item com `TopicFilter = 'casa/#'` (o filtro de tópicos assinado), e o `MessagesControl` desse item (o controle que mostra as mensagens recebidas; aqui um `TMemo`) aponta para o `mMensagens`: as mensagens aparecem no memo sem uma linha de código. Em `Publications` há duas mensagens com nome, `Topic` e `Payload` (`ligar` e `desligar`).
2. **As ações.** Num `TActionList`, `actConectar` (`TRALMQTTConnect`) e `actDesconectar` (`TRALMQTTDisconnect`) têm `Client = Client1`; `actLigar` e `actDesligar` (`TRALMQTTPublish`) têm `Client = Client1` e `Publication`, o nome do item de `Publications` que a ação publica. Cada ação se habilita e se desabilita sozinha, conforme a conexão.
3. **Os botões.** Cada botão tem `Action` apontando para uma ação.

O `Principal.pas` não tem método nenhum: só declara os componentes.

## Como rodar

Rode o [MQTTBrokerExample](../../../Delphi/Console/MQTTBrokerExample/README.md) antes. Instale `RALModuleMQTTPackage` (e o `RALModuleMQTTDsgn`) na IDE.

- Delphi: abra `Delphi/VCL/MQTTActions/MQTTActions.dproj`.
- Lazarus: abra `Lazarus/LCL/MQTTActions/mqttactions.lpi` (pacotes `pascalral` e `ralmodulemqttpackage`).

Compile e execute: **Conectar**, depois **Ligar a luz** e **Desligar a luz**; o memo mostra `casa/sala/luz` com a mensagem que o próprio cliente publicou e recebeu de volta. Este exemplo só foi compilado: o formulário não foi aberto em tela.

## O que aparece na tela

Um painel com quatro botões e, abaixo, o memo com as mensagens recebidas do filtro `casa/#`.

## Depois

Guia: [Cliente MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt). Em seguida: [MQTTDataSet](../../../Delphi/VCL/MQTTDataSet/README.md) (as mensagens num grid).
