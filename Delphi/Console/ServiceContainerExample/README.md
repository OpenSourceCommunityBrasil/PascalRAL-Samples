# ServiceContainerExample

O **contêiner de serviços** guarda qual classe faz cada serviço da aplicação (envio de e-mail, repositório de clientes, numeração de pedidos) e quanto tempo cada instância vive. O handler da rota pede o serviço ao contêiner em vez de criar e liberar objetos à mão. Use quando vários handlers dividem os mesmos objetos, ou quando um objeto deve nascer e morrer com o pedido HTTP.

## Passo a passo

1. `RALRegisterService(TNumbering)` torna a classe conhecida pelo nome. Um serviço descende de `TRALService` (contado por referência: use-o pela interface).
2. `AddService('numbering', 'TNumbering', slSingleton, GUID)` declara o serviço: nome, classe, tempo de vida e a interface pela qual ele é pedido. `slSingleton` é um só para o programa; `slPerRequest`, um por pedido HTTP, liberado quando o pedido termina; `slTransient`, um novo a cada pedido ao contêiner.
3. O handler faz `Services.Resolve(IOrderDesk, vDesk, ARequest)` e usa o serviço; nunca o cria nem o libera. Um serviço também pede ao contêiner os de que depende (aqui o balcão pede a numeração).

## Como rodar

Pacotes: `PascalRAL`, `InProcRAL` (o motor que atende dentro do processo: nenhuma porta é aberta) e `RALHostingContainerPackage`. Compile e execute. Os fundamentos do servidor estão no [ConsoleApplication](../ConsoleApplication).

## O que aparece na tela

```
GET /order
  numbering made (once)
  order desk made for this request
  order desk freed with the request
  answer: order 1001 placed
GET /order
  order desk made for this request
  order desk freed with the request
  answer: order 1002 placed
```

A numeração nasce uma vez; o balcão nasce e morre a cada pedido.

## Depois

Guia: [Serviços](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servicos). Para avisar outras partes do programa sem acoplar, veja o [EventBusExample](../EventBusExample) (o barramento de eventos).
