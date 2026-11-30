# Balancer

> **Cenário, não exemplo de um recurso.** Este formulário junta de propósito o balanceador, o grupo de servidores, a verificação de saúde, o log de acesso e dois servidores de trás no mesmo programa, para você ver um balanceador inteiro funcionando na tela. Para ver cada recurso sozinho, use os exemplos de console: [ProxyExample](../../Console/ProxyExample) (proxy reverso e upstream) e [RALProxy](../../Console/RALProxy) (o balanceador como aplicação completa).

Um **balanceador de carga** recebe os pedidos numa porta e os reparte entre vários servidores iguais (o *upstream*, o grupo de servidores de trás); se um servidor cai, os pedidos vão para os outros. O `TRALBalancer` (pacote `RALModuleProxyPackage`) tem a sua própria escuta e não precisa de motor HTTP.

## O que o formulário mostra

Os componentes estão no formulário e são configurados no Object Inspector, não em código:

- `Upstream1` (`TRALUpstream`): os servidores de trás (`http://127.0.0.1:8101` e `:8102`), o motor com que o balanceador os chama (`EngineType`) e a verificação de saúde (`HealthCheck.Path`, o caminho `/quem`).
- `Balancer1` (`TRALBalancer`): a porta (8100), o caminho de estatísticas (`StatsPath`, `/status`), o upstream e o evento `OnAccess`, que recebe uma linha por pedido atendido (o log de acesso, mostrado na tela).

Ao abrir, o formulário sobe dois servidores RAL simples (A e B) nas portas 8101 e 8102.

## Como rodar

Pacotes: `PascalRAL`, `PascalRALDsgn`, `RALNetPackage`, `RALModuleProxyPackage`, `RALModuleProxyDsgn` e o motor `Indy` (`IndyRAL`) ou `fpHTTP` (`fpHTTPRAL`) dos servidores de trás. Compile o projeto, execute, clique em **Iniciar** e, em outro terminal (no Windows, use o `curl.exe` do sistema ou o navegador):

```
curl http://localhost:8100/quem
curl http://localhost:8100/status
```

**Testar servidores** faz o que o verbo de mesmo nome do `Upstream1` faz na IDE; **Parar** fecha a porta.

## O que aparece na tela

Os pedidos alternam entre os dois servidores (`servidor A, para <cliente>` e `servidor B, ...`), e o memo do formulário ganha uma linha de acesso para cada um.

## Depois

Guias: [Balanceador](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador) e [Balanceador dedicado](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/balanceador-dedicado).
