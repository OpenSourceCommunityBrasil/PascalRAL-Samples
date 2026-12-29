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
- `Delphi/Web` e `Lazarus/Web`: módulos de servidor web (ISAPI, Apache) e módulo web do fcl-web.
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
| `Console/DpmExample` | D | o RAL pelo Delphi Package Manager: as referências do DPM no `.dproj`, nada instalado na IDE | [instalacao-dpm](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/instalacao-dpm) |

## Recursos

<!-- INDICE-RECURSOS -->
### Rotas, módulos e corpo

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/RoutingExample` | D L | parâmetro tipado, parte opcional, curinga, QUERY | [rotas-avancadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas) |
| `Console/RouteGroupExample` | D L | grupo de rotas com guarda e versões | [rotas-avancadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas) |
| `Console/AnonRoutesExample` | D L | rotas com método anônimo (Delphi, FPC 3.3+) | [rotas-avancadas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/rotas-avancadas) |
| `Console/ModuleExample` | D L | um módulo próprio (grupo de rotas reutilizável) | [criar-modulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo) |
| `Console/ObjectsExample` | D L | objetos no corpo, validação | [objetos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/objetos) |
| `Console/ControllersExample` | D | um CRUD escrito como controller | [controllers](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/controllers) |
| `Console/HypermediaExample` | D L | links de hipermídia nas respostas | [hipermidia](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hipermidia) |
| `Console/StatefulExample` | D L | recursos com estado | [recursos-com-estado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/recursos-com-estado) |
| `VCL/HashExample, FMX/HashExample, LCL/HashExample` | D L | HMAC SHA-2 | [criptografia-externa](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-externa) |
| `VCL/CriptoExample, FMX/CriptoExample, LCL/CriptoExample` | D L | AES e base64 | [criptografia-externa](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-externa) |
| `VCL/CriptoPluginExample, LCL/CriptoPluginExample` | D L | corpo cifrado entre servidor e cliente (TRALCriptoPlugin) | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |

### Web, templates e APIs

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/WebExample` | D L | arquivos estáticos (`TRALWebModule`) | [web-module](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/web-module) |
| `Console/TemplateExample` | D L | templates Mustache | [templates](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/templates) |
| `Console/WebPagesExample` | D L | views, templates e HTMX | [paginas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/paginas) |
| `Console/WebSessionExample` | D L | sessão web (store ou cookie) | [sessoes](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/sessoes) |
| `Console/CSRFExample` | D L | proteção CSRF | [csrf](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/csrf) |
| `Console/UploadScanExample` | D L | antivírus nos uploads (ClamAV) | [uploads-antivirus](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/uploads-antivirus) |
| `Console/FileStoreExample` | D L | chave-valor em arquivo entre processos | [sessoes](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/sessoes) |
| `Console/GraphQLExample` | D L | um endpoint GraphQL | [graphql](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/graphql) |
| `Console/JSONRPCExample` | D L | JSON-RPC 2.0, servidor e cliente | [jsonrpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc) |
| `Console/JSONRPCBatchExample` | D L | lote de chamadas JSON-RPC | [jsonrpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc) |
| `Console/JSONRPCObjectExample` | D | um objeto exposto por RTTI | [jsonrpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc) |
| `Console/GrpcExample` | D L | servidor gRPC com chamada unária | [grpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc) |
| `Console/GrpcStreamingExample` | D L | os três fluxos do gRPC | [grpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc) |
| `Console/GrpcClientExample` | D L | cliente gRPC | [grpc](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/grpc) |
| `Console/WSSecurityExample` | D L | serviço SOAP com WS-Security | [ws-security](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/ws-security) |
| `Console/MCPExample` | D L | servidor MCP por HTTP | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/MCPStdioExample` | D L | servidor MCP por stdio | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/MCPClientExample` | D L | cliente MCP | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/MCPTasksExample` | D L | ferramenta MCP que roda como task | [mcp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/mcp) |
| `Console/SignalRExample` | D L | um hub SignalR | [signalr](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/signalr) |
| `Console/WebSocketExample` | D L | WebSocket: eco e cliente | [websocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/websocket) |
| `Console/HubExample` | D L | hub WebSocket com grupos e ralhub.js | [hubs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/hubs) |
| `VCL/LiveBindings`, `FMX/LiveBindings` | D | grade ligada ao JSON de uma API | [livebindings](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/livebindings) |

### Banco de dados

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `VCL/Database, LCL/Database` | D L | DBWare: módulo, conexão e dataset remoto | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `VCL/DBPool`, `LCL/DBPool` | D L | pool de conexões do banco | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `Console/PoolFetchExample` | D L | query e conexão do pool no seu código | [dbware](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware) |
| `Console/DataAPIExample` | D L | tabelas viram recursos REST com filtro | [dbware-recursos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/dbware-recursos) |

### Autenticação e segurança

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/IdentityExample` | D L | identidade e papéis de uma rota | [autorizacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autorizacao) |
| `Console/BasicAuthExample` | D L | login Basic e rota pública | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/JWTAuthExample` | D L | login que emite JWT, Bearer, chaves com kid | [autenticacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autenticacao) |
| `Console/AuthPolicyExample` | D L | políticas de autorização | [autorizacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/autorizacao) |
| `Console/TOTPExample` | D L | código de 6 dígitos (TOTP) | [senhas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas) |
| `Console/PasswordListExample` | D L | lista de senhas com hash | [senhas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/senhas) |
| `Console/CryptoCurvesExample` | D L | Ed25519, X25519 e AES-GCM | [criptografia-curvas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criptografia-curvas) |
| `Console/FeatureFlagsExample` | D L | feature flags | [feature-flags](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/feature-flags) |

### Operação e hospedagem

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/OperationsExample` | D L | saúde (live e ready) | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/LogExample` | D L | log de acesso | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/LogLevelExample` | D L | mensagens da aplicação no log, com nível | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/ProblemJsonExample` | D L | erros em problem+json | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/RateLimitExample` | D L | limite de pedidos por janela | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/ResponseCacheExample` | D L | cache de resposta e 304 | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/MetricsExample` | D L | métricas Prometheus | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/TraceExample` | D L | traceparent (W3C) | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/ClientRetryExample` | D L | retry do cliente | [operacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/operacao) |
| `Console/ProxyExample` | D L | proxy reverso com upstreams | [balanceador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador) |
| `Console/ForwardedExample` | D L | endereço real do cliente atrás de proxy | [atras-de-proxy](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/atras-de-proxy) |
| `Console/ServiceExample` | D L | serviço do Windows / daemon do systemd | [servico](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servico) |
| `Console/SchedulerExample` | D L | agendador de tarefas | [agendador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/agendador) |
| `Console/ConfigExample` | D L | configuração em camadas | [configuracao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/configuracao) |
| `Console/ServiceContainerExample` | D L | contêiner de serviços | [servicos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/servicos) |
| `Console/EventBusExample` | D L | barramento de eventos | [eventos](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/eventos) |
| `Console/JobQueueExample` | D L | fila de jobs persistente | [fila-de-jobs](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fila-de-jobs) |
| `Console/TaskExample` | D L | tarefas em segundo plano | [tarefas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/tarefas) |
| `Console/RedisExample` | D L | Redis/Valkey: comandos e pipeline | [redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis) |
| `Console/RedisStoreExample` | D L | limite compartilhado no Redis | [redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis) |
| `Console/RedisPubSubExample` | D L | pub/sub no Redis | [redis](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/redis) |
| `Console/FastCGIExample` | D L | aplicação FastCGI atrás do nginx | [fastcgi](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/fastcgi) |
| `Console/GatewayExample` | D L | SCGI e uwsgi atrás do nginx | [scgi-uwsgi](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/scgi-uwsgi) |
| `VCL/CGI, LCL/CGI_Module` | D L | aplicação CGI | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `Web/ISAPIExample` | D | extensão ISAPI do IIS | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `Web/ApacheExample` | L | módulo do Apache 2.4 | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `Web/WebModuleExample` | L | RAL dentro de um módulo web seu (CGI, fcl-web) | [iis-apache](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/iis-apache) |
| `VCL/DLL Module`, `LCL/DLL Module` | D L | rotas numa DLL carregada pelo servidor | [criar-modulo](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/criar-modulo) |

### Motores e protocolos

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/Http2Example` | D L | HTTP/2 com o NgHttp2 | [http2](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/http2) |
| `Console/QuicExample` | D L | servidor e cliente QUIC (MsQuic) | [quic](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/quic) |
| `Console/XSocketExample` | D | o motor XSocket | [motor-xsocket](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-xsocket) |
| `Console/AdvancedHttpExample` | L | o motor AdvancedHTTP (experimental) | [motor-advancedhttp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/motor-advancedhttp) |
| `Console/NetLoopExample` | D L | a rede própria do RAL, sem motor HTTP | [internos-utils](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/internos-utils) |

### E-mail e chat

| exemplo | IDE | o que mostra | guia |
|---|---|---|---|
| `Console/MailExample` | D L | envio pelo SMTP | [email-envio](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-envio) |
| `Console/DKIMExample` | D L | assinar e verificar DKIM | [email-verificacao](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-verificacao) |
| `Console/MailQueueExample` | D L | fila de envio de e-mail | [email-envio](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-envio) |
| `Console/MailboxServerExample` | D L | servidor de caixas (SMTP + IMAP) | [email-servidor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-servidor) |
| `Console/IMAPClientExample` | D L | cliente IMAP | [email-caixa](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-caixa) |
| `Console/MailRestExample` | D L | e-mail por HTTP | [email-rest](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-rest) |
| `Console/SMIMEExample` | D L | S/MIME: assinar e cifrar | [email-smime](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-smime) |
| `Console/OpenPGPExample` | D L | OpenPGP: assinar e cifrar | [email-openpgp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-openpgp) |
| `Console/OpenPGPPQExample` | D L | OpenPGP pós-quântico (chave v6, ML-DSA e ML-KEM) | [email-openpgp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/email-openpgp) |
| `Console/ChatBotExample` | D L | bot de chat: webhook e um comando | [chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot) |
| `Console/ChatTelegramExample` | D L | bot no Telegram | [chatbot-telegram](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-telegram) |
| `Console/ChatWhatsAppExample` | D L | bot no WhatsApp (Cloud API) com modelo | [chatbot-whatsapp](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-whatsapp) |
| `Console/ChatMessengerExample` | D L | bot no Messenger | [chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot) |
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
| `Console/PathTraversalExample` | D L | caminho que sobe de pasta recusado | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
| `Console/CORSExample` | D L | CORS e o preflight | [seguranca](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/seguranca) |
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
| `VCL/Balancer`, `LCL/Balancer` | D L | balanceador dedicado num formulário | [balanceador-dedicado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador-dedicado) |
| `VCL/QuicBenchmark`, `FMX/QuicBenchmark`, `VCL/Http2Benchmark` | D | medição de vazão (QUIC, HTTP/2) | [desempenho](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/desempenho) |
| `ThirdParty/99 Coders` | D | aplicações de terceiros | — |
