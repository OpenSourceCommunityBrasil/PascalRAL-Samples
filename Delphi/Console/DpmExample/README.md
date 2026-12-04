# DpmExample

O **DPM** ([Delphi Package Manager](https://github.com/DelphiPackageManager/DPM)) liga o RAL ao **projeto**, não à IDE: o `dpm install` baixa o pacote, compila no seu Delphi, guarda no cache do DPM e grava no `.dproj` o caminho de busca e a lista de pacotes. Use quando cada projeto deve escolher os seus pacotes e a versão deles, ou quando não quer instalar nada na IDE. Este exemplo é só Delphi (o DPM não atende o Lazarus) e o servidor é o mínimo; o básico de um servidor está em [ConsoleApplication](../ConsoleApplication).

> Os pacotes do RAL ainda **não foram publicados** no [delphi.dev](https://delphi.dev). Até lá, o `dpm restore` só funciona com um feed local montado a partir dos fontes (veja [Feed local](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/instalacao-dpm#feed-local)).

## Passo a passo

Os números 1 a 3 são os mesmos dos comentários `// 1.` do fonte.

1. As units do RAL (`RALServer`, `RALIndyServer`...) são achadas pelo `$(DPMSearch)`, o caminho de busca que o DPM grava no `.dproj`: as `.dcu` compiladas no cache, `%APPDATA%\.dpm\package_cache\delphi13.0\<id>\2.0.0\lib\<plataforma>`. Nada de *library path* e nenhum pacote do RAL instalado na IDE.
2. O id instalado foi o do motor, `OpenSourceCommunityBrasil.PascalRAL.Engine.Indy`. Ele trouxe sozinho o núcleo (`OpenSourceCommunityBrasil.PascalRAL`) e usa o Indy que vem com o Delphi.
3. `RALVERSION` mostra a versão do pacote para onde o projeto aponta.

O `RALDpmExample.dproj` já vem como o `dpm install` o deixa. Para fazer o mesmo num projeto seu:

```bat
dpm install OpenSourceCommunityBrasil.PascalRAL.Engine.Indy MeuServidor.dproj
```

O que ele grava no `.dproj` (veja o deste exemplo):

- um `PropertyGroup` com `DPMCompiler` (`delphi13.0`), `DPMCache` (o cache, se ninguém o trocou), `DPM` e um `DPMSearch` por plataforma;
- `$(DPMSearch);` na frente do `DCC_UnitSearchPath` da configuração `Base`;
- em `ProjectExtensions`, o bloco `<DPM><Packages>` com o id instalado e, dentro dele, o que ele trouxe;
- um `Import` do `DPM.CopyLocal.targets` do cache, que só vale se o arquivo existir.

## Como rodar

Delphi 13, Win32 ou Win64, com o DPM instalado:

1. `dpm restore RALDpmExample.dproj` (baixa e compila os dois pacotes no cache; com o feed local, acrescente `-Source=<nome do feed>`).
2. Abra `RALDpmExample.dproj` no Delphi 13 e compile, ou `msbuild RALDpmExample.dproj` num prompt do RAD Studio.
3. Execute e abra `http://localhost:8000/ping` no navegador (ou `curl http://localhost:8000/ping`): a resposta é `pong`. ENTER encerra.

Em outro Delphi, troque `delphi13.0` no `DPMCompiler` pelo seu (`delphi12.0`, `delphi10.4`...) e rode o `dpm restore` com `-compiler=12.0` (o motor Indy pelo DPM vai do 10 Seattle ao 13).

**Como este exemplo foi provado.** Na máquina de teste o `dpm restore` (DPM 0.9.313) aceitou as referências do `.dproj`, resolveu e baixou os dois pacotes do feed local para o cache, e parou ao compilar com `Unable to find install location for compiler [delphi13.0]`: aquele Windows não tinha a chave `HKCU\Software\Embarcadero\BDS\37.0\RootDir`, onde o DPM procura o Delphi. Os dois pacotes foram então compilados no cache com a mesma linha do MSBuild que o DPM usa, e o exemplo foi compilado pelo MSBuild sem *library path*, só com o `DPMCache` apontado para aquele cache, em Win32 e Win64.

## O que aparece na tela

```
PascalRAL 2.0.0 from the DPM: TRALIndyServer on port 8000
try http://localhost:8000/ping
press ENTER to end application...
```

E `GET /ping` responde `pong`.

## Depois

Guia: [Instalação pelo DPM](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/instalacao-dpm). Exemplo seguinte: [ConsoleApplication](../ConsoleApplication), o mesmo servidor com os pacotes instalados na IDE.
