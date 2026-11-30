# MQTTDataSet

As mensagens que um cliente MQTT recebe viram linhas de um dataset (uma tabela de dados do Delphi/Lazarus), e um grid as mostra sem código: o `TRALMQTTDataSetLink` (pacote `RALModuleMQTTDBPackage`, que exige o `RALDBPackage`) liga um `TRALMQTTClient` a qualquer `TDataSet` que aceite `Append`. Use para um painel de monitoramento, ou para guardar o que chega. Atenção: o sentido é do broker para o dataset (cada mensagem recebida vira uma linha); o `TRALMQTTDataSetLink` não publica as linhas de um dataset.

## Passo a passo

1. **O cliente.** `Client1`: `BrokerURL` (`mqtt://127.0.0.1:1883`), `Subscriptions` com `TopicFilter = 'casa/#'` (o filtro de tópicos assinado) e `Active = True`, que conecta quando o formulário abre.
2. **A tabela.** Em memória: `TFDMemTable` no Delphi (é do FireDAC, a biblioteca de dados do Delphi, que precisa estar instalada: edições Professional ou superior) e `TBufDataset` no Lazarus. Tem os campos `Topic`, `Payload`, `QoS`, `Retain` e `Received`; o link preenche os que encontrar. Um `TDataSource` e um `TDBGrid` mostram as linhas. O único código do formulário abre a tabela (`CreateDataSet`), porque o link só acrescenta linhas a um dataset aberto.
3. **O link.** `Link1`: `Client`, `DataSet` e `MaxRows` (100; passando disso a linha mais antiga sai). A propriedade `Subscription` do `Link1` (no Object Inspector, a janela de propriedades da IDE) fica vazia aqui, e vazia quer dizer toda mensagem que o cliente recebe; preenchida com um filtro, só as que casam com ele viram linha.

## Como rodar

Rode o [MQTTBrokerExample](../../../Delphi/Console/MQTTBrokerExample/README.md), depois este formulário, depois o [MQTTClientExample](../../../Delphi/Console/MQTTClientExample/README.md): as mensagens `casa/sala/luz` e `casa/cozinha/temperatura` aparecem como linhas do grid. Instale `RALModuleMQTTPackage`, `RALModuleMQTTDBPackage` e `RALDBPackage` na IDE.

- Delphi: abra `Delphi/VCL/MQTTDataSet/MQTTDataSet.dproj`.
- Lazarus: abra `Lazarus/LCL/MQTTDataSet/mqttdataset.lpi`.

Este exemplo só foi compilado: o formulário não foi aberto em tela.

## O que aparece na tela

Um grid com as colunas Topic, Payload, QoS, Retain e Received, uma linha por mensagem recebida.

## Depois

Guia: [Cliente MQTT](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt). Antes: [MQTTActions](../../../Delphi/VCL/MQTTActions/README.md).
