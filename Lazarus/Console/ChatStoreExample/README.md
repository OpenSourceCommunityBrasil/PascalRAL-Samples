# ChatStoreExample

O robô de chat (`TRALChatBot`) guarda o estado de cada conversa (as *sessões*: a etapa de um fluxo, o que o usuário já respondeu) num *store* (o lugar onde as sessões ficam guardadas). Um *canal* é a rede de onde vêm as mensagens (WhatsApp, Telegram, o console...) e `TRALChatFlow` é o componente que conduz uma conversa em etapas, guardando em qual etapa cada usuário está. Sem nada configurado é a memória, e reiniciar o programa faz toda conversa recomeçar. Use `TRALChatStore` (memória com um arquivo-diário, para um processo só) ou `TRALChatDBStore` (uma tabela do banco, para várias instâncias do mesmo robô) quando a conversa precisa sobreviver. Este exemplo não usa conta de chat: grava e lê a sessão direto em `Bot.Sessions`, o mesmo lugar onde os canais e o `TRALChatFlow` guardam o estado.

## Passo a passo

1. Escolha o store pelo argumento do programa (a única linha que muda):
   - `file`: `TRALChatStore` com `PersistFile`; o arquivo `chat.journal`, também ao lado do executável, é lido ao ser atribuído e regravado a cada mudança.
   - `db`: `TRALChatDBStore` (pacote `RALModuleChatDBPackage`) com `DBModule` apontando para um `TRALDBModule` SQLite (o arquivo `chat.db`, criado ao lado do executável); a tabela `ral_chat_store` é criada no primeiro uso.
2. `Bot.Store := Store` põe as sessões do robô nele.
3. `Bot.Sessions.GetValue/SetValue(canal, conversa, nome)` lê e grava um valor da conversa; aqui, o número de visitas de `ana` no canal `console`.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleChatPackage`, `RALModuleChatDBPackage`, `RALDBPackage` e o do acesso (`RALDBFireDACPackage` no Delphi, `raldbsqldbpackage` no Lazarus). **Rode duas vezes cada modo**:

```
ChatStoreExample file
ChatStoreExample file
ChatStoreExample db
ChatStoreExample db
```

## O que aparece na tela

```
store: file, visits of ana before this run: 0
visits of ana now: 1
store: file, visits of ana before this run: 1
visits of ana now: 2
store: db, visits of ana before this run: 0
visits of ana now: 1
store: db, visits of ana before this run: 1
visits of ana now: 2
```

Os dois modos têm contagens separadas (um arquivo, uma tabela). A sessão expira depois de `SessionTimeout` segundos sem mensagem (padrão 1800), então rodar de novo depois de meia hora recomeça de zero.

## Depois

Guia: [Chatbot](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot) e [Conversa em etapas](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/chatbot-fluxo), seção "Reiniciar sem perder a conversa". Para o robô respondendo de verdade, veja o [ChatBotExample](../ChatBotExample).
