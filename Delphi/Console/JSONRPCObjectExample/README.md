# JSONRPCObjectExample

Em vez de declarar um método JSON-RPC por vez, você pode expor **um objeto inteiro**: os métodos públicos da classe viram métodos JSON-RPC, com os tipos dos parâmetros lidos pela *RTTI estendida* (as informações de tipo que o compilador guarda sobre a classe). Use quando já tem uma classe de regras de negócio e quer chamá-la de fora sem escrever um manipulador por método. O recurso existe **só no Delphi 2010 em diante**; no Lazarus declare os métodos um a um, como no [JSONRPCExample](../JSONRPCExample).

## Passo a passo

1. Exponha o objeto: `RALJSONRPCRegisterObject(Modulo.Dispatcher, Calculadora, 'calc')` declara `calc.Sum` e `calc.Divide` (o prefixo é opcional). Só aparece o que a classe do objeto declara; os métodos de `TObject` ficam de fora. O servidor é um `TRALInProcServer` na memória e o módulo é o `TRALJSONRPCModule`; os fundamentos de um servidor estão no [ConsoleApplication](../ConsoleApplication).
2. O cliente (`TRALClient` com o motor `InProc` e o endereço `inproc://calc`, mais um `TRALJSONRPCClient`) chama pelo nome com `CallText`, os parâmetros por posição (`[2, 3]`) ou por nome (`{"A": 10, "B": 4}`, os nomes da própria declaração do método).
3. Um erro do método (aqui, `ERALJSONRPCError.CreateRPC(-1, 'Division by zero', ...)` quando o divisor é zero) volta ao cliente como a mesma exceção, com `Code`, `Message` e `Data`.
4. Antes de liberar o objeto, `RALJSONRPCUnregisterObject` retira os métodos do módulo.

## Como rodar

Pacotes: `PascalRAL`, `RALModuleJSONRPCPackage` e `InProcRAL`. Compile e execute `RALJSONRPCObjectExample.dpr` no Delphi (não há versão Lazarus). O programa chama a si mesmo e sai; não usa porta.

## O que aparece na tela

```
calc.Sum(2, 3)     = 5
calc.Divide(10, 4) = 2.5
calc.Divide(1, 0)  = error -1 "Division by zero" data {"divisor":0}
```

## Depois

Guia: [JSON-RPC 2.0](https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/jsonrpc) (seção "Um objeto inteiro, por RTTI"). Método por método, com parâmetros declarados e notificações: [JSONRPCExample](../JSONRPCExample).
