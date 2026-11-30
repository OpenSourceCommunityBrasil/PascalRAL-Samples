# PascalRAL-Samples

Exemplos de uso do [PascalRAL](https://github.com/OpenSourceCommunityBrasil/PascalRAL) (Pascal Rapid API Library).

## Branches

- **`dev`**: os exemplos do **RAL 2.0**. Os servidores ligam plugins (`TRALCompressPlugin`,
  `TRALCriptoPlugin`, `TRALCORSPlugin`...) no lugar das propriedades que o `TRALServer` perdeu
  (`CompressType`, `CriptoOptions`, `CORSOptions`, `Security`), e os projetos usam os nomes de
  pacote da 2.0 (`PascalRAL`, `IndyRAL`, `RAL<Categoria><Item>Package`...).
- **`1.2`** e **`master`**: os exemplos do **RAL 1.x**. Para levar um projeto 1.x à 2.0, veja
  o [migrador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/migrador).

## Como os exemplos estão organizados

- `Delphi/Console` e `Lazarus/Console`: programas de console, com o mesmo fonte nas duas IDEs
  (`.dpr` + `.dproj`, `.lpr` + `.lpi`).
- `Delphi/VCL`, `Delphi/FMX` e `Lazarus/LCL`: formulários, para o que se configura no designer.
- `Delphi/Web` e `Lazarus/Web`: módulos de servidor web (ISAPI, Apache).
- `ThirdParty`: aplicações de terceiros feitas com o RAL.

Cada pasta tem um `README.md` com o passo a passo. Os exemplos de **recurso** mostram um
recurso só, com os passos numerados no fonte (`// 1.`, `// 2.`...). Os **cenários** juntam
vários recursos de propósito, como uma aplicação de verdade.

Na tabela, **D** = Delphi e **L** = Lazarus.

## Primeiros passos

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/ConsoleApplication` | D L | o menor servidor: um motor, uma rota, `Start` | [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas) |
| `VCL/Basic Server`, `FMX/Basic Server`, `LCL/Basic Server` | D L | servidor num formulário, uma pasta por motor | [qual-motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor) |
| `VCL/Basic Client`, `FMX/Basic Client`, `LCL/Basic Client` | D L | cliente num formulário | [cliente](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente) |
| `Console/URIParams` | D L | parâmetros no caminho da rota | [rotas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas) |
| `Console/InProcTestExample` | D L | servidor e cliente no mesmo processo, sem porta (testes) | [testes-em-memoria](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/testes-em-memoria) |

## Recursos

<!-- INDICE-RECURSOS -->
### Rotas, módulos e corpo

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/RoutingExample` | D L | rotas com tipo, grupos, versões | [rotas-avancadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas) |
| `Console/ModuleExample` | D L | um módulo próprio (grupo de rotas reutilizável) | [criar-modulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo) |
| `Console/ObjectsExample` | D L | objetos no corpo, validação | [objetos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) |
| `Console/ControllersExample` | D | um CRUD escrito como controller | [controllers](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers) |
| `Console/HypermediaExample` | D L | links de hipermídia nas respostas | [hipermidia](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hipermidia) |
| `Console/StatefulExample` | D L | recursos com estado | [recursos-com-estado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/recursos-com-estado) |
| `VCL/Cripto Sample`, `FMX/Cripto Sample`, `LCL/Cripto Sample` | D L | corpo cifrado com AES | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |

### Web, templates e APIs

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/WebExample` | D L | arquivos estáticos (`TRALWebModule`) | [web-module](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/web-module) |
| `Console/TemplateExample` | D L | templates Mustache | [templates](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/templates) |
| `Console/WebPagesExample` | D L | páginas com views, sessão, CSRF e upload | [paginas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/paginas) |
| `Console/GraphQLExample` | D L | um endpoint GraphQL | [graphql](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/graphql) |
| `Console/JSONRPCExample` | D L | JSON-RPC 2.0, servidor e cliente | [jsonrpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc) |
| `Console/GrpcExample` | D L | serviço gRPC e as quatro formas de chamada | [grpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc) |
| `Console/WSSecurityExample` | D L | serviço SOAP com WS-Security | [ws-security](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/ws-security) |
| `Console/MCPExample` | D L | servidor e cliente MCP | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/SignalRExample` | D L | um hub SignalR | [signalr](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/signalr) |
| `Console/WebSocketExample` | D L | WebSocket: eco, hub, cliente | [websocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/websocket) |
| `VCL/LiveBindings`, `FMX/LiveBindings` | D | grade ligada ao JSON de uma API | [livebindings](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/livebindings) |

### Banco de dados

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `VCL/Database`, `LCL/Database` | D L | DBWare: datasets remotos | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `VCL/DBPool`, `LCL/DBPool` | D L | pool de conexões do banco | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `Console/DataAPIExample` | D L | tabelas viram recursos REST com filtro | [dbware-recursos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware-recursos) |

### Autenticação e segurança

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/IdentityExample` | D L | identidade, papéis e políticas | [autorizacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autorizacao) |
| `Console/CryptoCurvesExample` | D L | Ed25519, X25519 e AES-GCM | [criptografia-curvas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-curvas) |
| `Console/FeatureFlagsExample` | D L | feature flags | [feature-flags](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/feature-flags) |

### Operação e hospedagem

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/OperationsExample` | D L | saúde, log, métricas e trace | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/ServiceExample` | D L | serviço do Windows / daemon do systemd | [servico](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servico) |
| `Console/ServicesEventsExample` | D L | contêiner de serviços e eventos | [servicos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servicos) |
| `Console/JobQueueExample` | D L | fila de jobs persistente | [fila-de-jobs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fila-de-jobs) |
| `Console/TaskExample` | D L | tarefas em segundo plano | [tarefas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/tarefas) |
| `Console/RedisExample` | D L | cliente Redis/Valkey | [redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis) |
| `Console/FastCGIExample` | D L | aplicação FastCGI atrás do nginx | [fastcgi](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fastcgi) |
| `Console/GatewayExample` | D L | SCGI e uwsgi atrás do nginx | [scgi-uwsgi](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/scgi-uwsgi) |
| `VCL/CGI`, `LCL/CGI`, `LCL/CGI_Module` | D L | aplicação CGI | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `Web/ISAPIExample` | D | extensão ISAPI do IIS | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `Web/ApacheExample` | L | módulo do Apache 2.4 | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `VCL/DLL Module`, `LCL/DLL Module` | D L | rotas numa DLL carregada pelo servidor | [criar-modulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo) |

### Motores e protocolos

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/Http2Example`, `VCL/HTTP2` | D L | HTTP/2 com o NgHttp2 | [http2](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/http2) |
| `Console/XSocketExample` | D | o motor XSocket | [motor-xsocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-xsocket) |
| `Console/AdvancedHttpExample` | L | o motor AdvancedHTTP (experimental) | [motor-advancedhttp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-advancedhttp) |
| `Console/NetLoopExample` | D L | a rede própria do RAL, sem motor HTTP | [internos-utils](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/internos-utils) |

### E-mail e chat

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/MailExample` | D L | enviar e receber e-mail | [email](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email) |
| `Console/MailboxServerExample` | D L | servidor de caixas de correio | [email-servidor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-servidor) |
| `Console/MailRestExample` | D L | e-mail por HTTP | [email-rest](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-rest) |
| `Console/MailSecurityExample` | D L | S/MIME e OpenPGP | [email-smime](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-smime) |
| `Console/ChatBotExample` | D L | bot de chat (Telegram, WhatsApp, Messenger) | [chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot) |
| `VCL/ChatFlow`, `LCL/ChatFlow` | D L | fluxo de conversa montado no formulário | [chatbot-fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-fluxo) |

### MQTT

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/MQTTBrokerExample` | D L | um broker MQTT 3.1.1/5.0 | [broker-mqtt](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/broker-mqtt) |
| `Console/MQTTClientExample` | D L | conectar, assinar, publicar e receber | [cliente-mqtt](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt) |
| `Console/MQTTReliabilityExample` | D L | QoS 1 e 2, retida, última vontade, sessão persistente | [mqtt-confiabilidade](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-confiabilidade) |
| `Console/MQTTAuthExample` | D L | login Basic e SCRAM no broker | [mqtt-seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-seguranca) |
| `Console/MQTTRestExample` | D L | publicar por HTTP (ponte REST) | [mqtt-rest](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-rest) |
| `Console/MQTTSNGatewayExample` | D L | gateway MQTT-SN (UDP) na frente do broker | [mqtt-sn](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-sn) |
| `Console/MQTTSNClientExample` | D L | cliente MQTT-SN: registrar tópico e publicar | [mqtt-sn](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mqtt-sn) |
| `VCL/MQTTActions, LCL/MQTTActions` | D L | ações do cliente ligadas a botões no designer | [cliente-mqtt](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt) |
| `VCL/MQTTDataSet, LCL/MQTTDataSet` | D L | cada mensagem recebida vira uma linha de dataset | [cliente-mqtt](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt) |

### Login

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/DigestAuthExample` | D L | Digest: servidor e cliente | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/OAuth2ServerExample` | D L | servidor OAuth2 emitindo tokens (client credentials, PKCE) | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/OAuth2ClientExample` | D L | cliente OAuth2 que pega e renova o token sozinho | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/OAuth2LoopbackExample` | D L | login de programa desktop pelo navegador | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/OIDCClientExample` | D L | login OpenID Connect contra um provedor | [oidc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/oidc) |
| `Console/PasswordHashExample` | D L | hash de senha (Argon2id, bcrypt, scrypt, PBKDF2) | [senhas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas) |

### Proteção e tráfego (plugins)

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/IPListExample` | D L | lista branca e lista negra de endereços | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/BruteForceExample` | D L | bloqueio depois de senhas erradas | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/FloodExample` | D L | bloqueio de quem manda pedidos demais | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/RequestLimitsExample` | D L | tamanho máximo do pedido (413) | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/SecurityHeadersExample` | D L | cabeçalhos de segurança da resposta | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/ConcurrencyExample` | D L | teto de pedidos simultâneos (503) | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/JSONBodyExample` | D L | corpo JSON lido como params | [lista-plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins) |
| `Console/HttpsRedirectExample` | D L | HTTP respondendo 301 para o HTTPS | [atras-de-proxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/atras-de-proxy) |
| `Console/MaintenanceExample` | D L | modo manutenção ligado e desligado em execução | [lista-plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins) |
| `Console/MethodOverrideExample` | D L | X-HTTP-Method-Override | [lista-plugins](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/lista-plugins) |

### HTTPS

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/SelfSignedExample` | D L | HTTPS com certificado gerado sozinho, cliente por pin | [certificado-automatico](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/certificado-automatico) |
| `Console/HttpSysCertExample` | D | certificado ligado ao http.sys pelo programa | [certificado-automatico](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/certificado-automatico) |

### Dados, formatos e fluxo

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/StorageFormatsExample` | D L | o mesmo dataset em JSON, BIN, CSV, BSON e XML | [storage-xml](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/storage-xml) |
| `Console/CompressionExample` | D L | gzip, deflate, Brotli e Zstandard | [desempenho](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/desempenho) |
| `Console/XMLExample` | D L | ler e escrever XML, DOM com caminhos | [xml](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/xml) |
| `LCL/DatabaseSQLDB` | L | cliente DBWare com TRALDBBufDataset (SQLDB) | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `Console/SSEExample` | D L | eventos do servidor (SSE) | [resposta-em-fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/resposta-em-fluxo) |
| `Console/StreamDownloadExample` | D L | resposta grande em pedaços | [resposta-em-fluxo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/resposta-em-fluxo) |
| `Console/JobQueueDBExample` | D L | fila de jobs guardada no SQLite | [fila-de-jobs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fila-de-jobs) |
| `Console/GraphQLDBExample` | D L | tabelas viram tipos GraphQL | [graphql](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/graphql) |
| `Console/MCPDBToolsExample` | D L | ferramentas MCP que consultam o banco | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/ChatStoreExample` | D L | onde guardar o estado da conversa do bot | [chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot) |

### Escala

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/HubRedisExample` | D L | hub WebSocket entre duas instâncias pelo Redis | [hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs) |
| `Console/HubMQTTExample` | D L | o mesmo pelo MQTT | [hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs) |
| `Console/EventBusMQTTExample` | D L | evento de uma instância ouvido na outra | [eventos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/eventos) |

### E-mail e chat (canais)

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/POP3ServerExample` | D L | caixa de correio servida por POP3 | [email-caixas-servidor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixas-servidor) |
| `Console/POP3ClientExample` | D L | listar e baixar mensagens por POP3 | [email-caixa](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixa) |
| `Console/MailVerifierExample` | D L | SPF, DKIM e DMARC de uma mensagem recebida | [email-verificacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-verificacao) |
| `Console/ChatDiscordExample` | D L | bot no Discord | [chatbot-discord](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-discord) |
| `Console/ChatSlackExample` | D L | bot no Slack | [chatbot-slack](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-slack) |
| `Console/ChatTeamsExample` | D L | bot no Teams | [chatbot-teams](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-teams) |
| `Console/ChatGatewayExample` | D L | WhatsApp por gateway não oficial | [chatbot-gateway](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-gateway) |
| `Console/ChatWhatsAppWebExample` | D L | WhatsApp sem API oficial (número de teste!) | [chatbot-whatsapp-web](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-whatsapp-web) |

### Objetos e contratos

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/ObjectClientExample` | D L | objetos indo e voltando como JSON | [objetos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) |
| `Console/OpenAPIImportExample` | D L | unit Pascal gerada de um openapi.json | [objetos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) |
| `Console/RestProxyExample` | D | chamar uma API por uma interface | [controllers](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers) |
| `Console/ProtobufExample` | D L | .proto, unit gerada e codificação | [protobuf](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/protobuf) |
| `Console/ApiExportExample` | D L | OpenAPI e coleção Postman gravadas em arquivo | [swagger](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/swagger) |
| `Console/WSDLExportExample` | D L | WSDL de um serviço SOAP gravado em arquivo | [modulo-soap](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/modulo-soap) |
| `VCL/SOAPAction, LCL/SOAPAction` | D L | chamada SOAP ligada a um botão | [cliente-soap](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-soap) |

### Clientes

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/ClientEnginesExample` | D L | o mesmo pedido por cada motor de cliente | [qual-motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/qual-motor) |
| `Console/WebSocketProxyExample` | D L | cliente WebSocket saindo por proxy HTTP ou SOCKS | [websocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/websocket) |
<!-- /INDICE-RECURSOS -->

## Cenários

| exemplo | IDE | o que junta | guia |
|---|---|---|---|
| `Console/RALProxy` | D L | balanceador e proxy reverso no modelo do NGINX | [ralproxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/ralproxy) |
| `Console/ProxyExample` | D L | proxy reverso com upstreams | [balanceador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador) |
| `VCL/Balancer`, `LCL/Balancer` | D L | balanceador dedicado num formulário | [balanceador-dedicado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador-dedicado) |
| `VCL/QuicBenchmark`, `FMX/QuicBenchmark`, `VCL/Http2Benchmark` | D | medição de vazão (QUIC, HTTP/2) | [desempenho](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/desempenho) |
| `ThirdParty/99 Coders` | D | aplicações de terceiros | — |
