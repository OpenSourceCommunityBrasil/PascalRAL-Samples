# HttpSysCertExample

O http.sys (o servidor HTTP do núcleo do Windows) **não lê arquivo de certificado**: serve o que `netsh http add sslcert` ligou à porta, num repositório da máquina. Aqui o programa faz essa ligação sozinho: o `TRALSelfSignedPlugin` cria o certificado e o `RALHttpSysCert` o importa em `LocalMachine\My` e o liga à porta. Use quando o servidor fica no http.sys e você não quer rodar `netsh sslcert` à mão.

O motor é o Synopse (a biblioteca mORMot2, do projeto Synopse). Ele tem três modos: `smThreads` (uma thread por conexão), `smAsync` (laço de eventos) e `smHttpSys` (o http.sys, o único com HTTP/2). Este exemplo usa `smHttpSys`.

Somente Delphi e somente Windows (por isso não há par em Lazarus). Os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).

## Pré-requisito manual

O programa **não** reserva a URL. Antes da primeira execução, num prompt de administrador, rode uma vez:

```
netsh http add urlacl url=https://+:8443/ user=Everyone
```

Isso autoriza o programa a escutar essa URL. Só o certificado é ligado pelo programa.

## Passo a passo

1. `TRALSynopseServer` com `Mode := smHttpSys` e o plugin ligado a ele (`Server := ...`): ao ativar, o plugin importa o certificado e o liga a `0.0.0.0:8443` e `[::]:8443`.
2. `HttpSysBoundThumbprint(8443)` lê o que o http.sys serve agora: é o SHA-1 do certificado do plugin.
3. Ao sair, `HttpSysUnbindCertificate(8443)` desfaz a ligação.

## Como rodar

Pacotes: `SynopseRAL`, `PascalRAL` e `RALPluginTLSPackage`. O código-fonte do mORMot2 precisa estar no caminho de busca do compilador. **Precisa de um prompt de administrador** (como o `netsh`) e da reserva da URL acima. Sem administrador o programa diz `Could not bind the certificate (run as administrator)` e sai. Este exemplo foi apenas compilado (Delphi 13); rodar como administrador fica com o dono.

## O que aparece na tela

Formato esperado (não executado aqui):

```
Bound to port 8443 before: 
Bound to port 8443 now:    <SHA-1 do certificado>
Certificate SHA-1:         <o mesmo, com separadores>
Try: https://localhost:8443/hello   Press Enter to stop
```

## Depois

Guias: [Certificado automático](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/certificado-automatico) e [HTTPS no motor](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/https-interno#mormot2-smhttpsys-windows).
