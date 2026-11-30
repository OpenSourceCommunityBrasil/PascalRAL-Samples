# LiveBindingsFMX (FireMonkey)

**LiveBindings** é o mecanismo do Delphi que liga controles visuais (grade, campos de edição) a uma fonte de dados sem código: o que muda na fonte aparece na tela e o que você edita volta para a fonte. Aqui a fonte é o JSON que um `TRALClient` recebe de uma API: o `TRALJSONBindSourceAdapter` (pacote `RALClientLiveBindingsPackage`) guarda os registros e os mostra como campos. Use para telas de cadastro sobre uma API JSON, sem montar a ponte à mão. Um `TRALInProcServer` no próprio formulário faz o papel da API (o cliente o chama dentro do processo, sem porta), então o exemplo roda sozinho.

## Passo a passo

Os números são os mesmos dos comentários `// 1.` do fonte. A ligação em si está no formulário (designer), não em código: `RALJSONBindSourceAdapter1` (propriedades `Client`, `Route` e `FieldDefs`) -> `AdapterBindSource1` (`TAdapterBindSource`) -> `LinkGridToDataSource1` (a grade) e `LinkControlToFieldNome` (o campo `Nome`).

1. A API: uma rota `pessoas` que responde uma lista de pessoas em JSON.
2. O `TRALClient` do formulário aponta para esse servidor (`inproc://api`). O adaptador usa esse cliente e a `Route` `pessoas`; `FieldDefs` define os campos no design (`id:integer`, `name`, `score:float`, `active:boolean`), que assim aparecem no designer antes de haver dados.
3. **Carregar** chama `Execute` (um GET de `pessoas`): a grade e o campo seguem o adaptador. Edite na grade ou no campo.
4. **Ver JSON** mostra o JSON com as edições (`ToJSON`).

## Como rodar

Delphi 10.2 em diante (por causa do `FMX.Grid.Style`; testado no 10.2 e no 13, Win32 e Win64). Projeto: `LiveBindingsFMX.dpr`. Pacotes: `PascalRAL`, `RALClientLiveBindingsPackage` e `InProcRAL`. Compile, execute e clique em **Carregar**.

## O que aparece na tela

A grade com as três pessoas (Ana, Bruno e Carla, com `id`, `name`, `score` e `active`), o campo **Nome** com o nome da linha selecionada, e, depois de **Ver JSON**, o texto JSON dos registros no memo. Este formulário só foi compilado aqui, não executado (é um programa de janela).

## Depois

Guia: [LiveBindings](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/livebindings).
