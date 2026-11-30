program ralObjectClientExample;
{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALClient,
  {$IFDEF FPC}RALfpHTTPClient{$ELSE}RALIndyClient{$ENDIF},
  RALObjectJSON, RALObjectBinding, RALObjectClient;

// The typed client: objects go to the API and come back as JSON, with no
// JSON handling in your code. Run ObjectsExample first; the server comes from
// RAL_OBJECTS_HOST and RAL_OBJECTS_PORT (default 127.0.0.1:8000).

type
  // The classes mirror the server's contract (the JSON names are its property names)
  TItem = class(TCollectionItem)
  private
    FPreco: Double;
    FProduto: StringRAL;
    FQtd: Integer;
  published
    property Produto: StringRAL read FProduto write FProduto;
    property Qtd: Integer read FQtd write FQtd;
    property Preco: Double read FPreco write FPreco;
  end;

  TPedido = class(TRALObject)
  private
    FCliente: StringRAL;
    FEmail: StringRAL;
    FId: Integer;
    FItens: TCollection;
  public
    constructor Create; override;
    destructor Destroy; override;
  published
    property Id: Integer read FId write FId;
    property Cliente: StringRAL read FCliente write FCliente;
    property Email: StringRAL read FEmail write FEmail;
    property Itens: TCollection read FItens;
  end;

constructor TPedido.Create;
begin
  inherited Create;
  FItens := TCollection.Create(TItem);
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Client: TRALClient;
  Api: TRALObjectClient;
  Order, Created: TPedido;
  Item: TItem;
  Status: Integer;
begin
  RALObjectSettings.JSON.Naming := onCamel;   // as the server does
  Client := TRALClient.Create(nil);
  Api := TRALObjectClient.Create(Client);
  Order := TPedido.Create;
  Created := TPedido.Create;
  try
    {$IFDEF FPC}
    Client.EngineType := 'fpHTTP';
    {$ELSE}
    Client.EngineType := 'Indy';
    {$ENDIF}
    Client.BaseURL.Text := 'http://' + Env('RAL_OBJECTS_HOST', '127.0.0.1') + ':' +
      Env('RAL_OBJECTS_PORT', '8000');

    // 1. Fill an object
    Order.Cliente := 'Ana';
    Order.Email := 'ana@x.com';
    Item := TItem(Order.Itens.Add);
    Item.Produto := 'Cafe';
    Item.Qtd := 2;
    Item.Preco := 12.5;

    // 2. Post it: the answer is read into another object
    Status := Api.Post('/pedidos', Order, Created);
    WriteLn('POST /pedidos: ', Status, ', id ', Created.Id, ', ',
      Created.Itens.Count, ' item(s), first: ', TItem(Created.Itens.Items[0]).Produto);

    // 3. A broken rule is a status and the problem+json text, not an exception
    Order.Cliente := '';
    Status := Api.Post('/pedidos', Order);
    WriteLn('POST without customer: ', Status);
    WriteLn(Api.LastText);
  finally
    Created.Free;
    Order.Free;
    Api.Free;
    Client.Free;
  end;
end.
