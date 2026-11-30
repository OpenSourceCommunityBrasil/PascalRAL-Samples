program RALRestProxyExample;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  RALTypes, RALClient, RALIndyClient,
  RALObjectJSON, RALControllers, RALRestProxy;

// An API called through an interface: the attributes describe the routes and
// TRALRestProxy.Make builds the client (Delphi only: it uses TVirtualInterface).
// Run ControllersExample first; the server comes from RAL_CONTROLLERS_HOST and
// RAL_CONTROLLERS_PORT (default 127.0.0.1:8000).

type
  // The same class the server uses (the JSON names are its property names)
  TProduto = class(TRALObject)
  private
    FId: Integer;
    FNome: string;
    FPreco: Double;
  published
    property Id: Integer read FId write FId;
    property Nome: string read FNome write FNome;
    property Preco: Double read FPreco write FPreco;
  end;

  // 1. The API as an interface: a verb and a route on each method
  IProdutos = interface(IInvokable)
    ['{6B0F1E1A-7C38-4C55-9C3C-2B1E5A0C9D11}']
    [GET('/produtos/{id}')]
    function Obter(id: Integer): TProduto;
    [POST('/produtos')]
    function Criar(AProduto: TProduto): TProduto;
    [GET('/produtos')]
    function Listar([FromQuery('nome')] AFiltro: string): TArray<TProduto>;
  end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Client: TRALClient;
  Api: IProdutos;
  Novo, Lido: TProduto;
  Lista: TArray<TProduto>;
  Item: TProduto;
begin
  Client := TRALClient.Create(nil);
  Novo := TProduto.Create;
  try
    Client.EngineType := 'Indy';
    Client.BaseURL.Text := 'http://' + Env('RAL_CONTROLLERS_HOST', '127.0.0.1') + ':' +
      Env('RAL_CONTROLLERS_PORT', '8000');

    // 2. One call builds the client for the interface
    Api := TRALRestProxy.Make<IProdutos>(Client);

    // 3. Call the methods: the proxy makes the request and reads the answer
    Novo.Nome := 'Cafe';
    Novo.Preco := 12.5;
    Lido := Api.Criar(Novo);
    try
      WriteLn('Criar: id ', Lido.Id, ', ', Lido.Nome);
    finally
      Lido.Free;
    end;
    Lido := Api.Obter(1);
    try
      WriteLn('Obter(1): ', Lido.Nome, ', ', Lido.Preco:0:2);
    finally
      Lido.Free;
    end;
    Lista := Api.Listar('caf');
    for Item in Lista do
    begin
      WriteLn('Listar(caf): ', Item.Nome);
      Item.Free;
    end;

    // 4. A 4xx or 5xx answer raises ERALRestProxy with Status and Body
    try
      Api.Obter(99).Free;
    except
      on E: ERALRestProxy do
        WriteLn('Obter(99): status ', E.Status);
    end;
  finally
    Api := nil;
    Novo.Free;
    Client.Free;
  end;
end.
