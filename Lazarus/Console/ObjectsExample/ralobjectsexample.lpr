program ralobjectsexample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALServer, RALRoutes, RALRequest, RALResponse, RALTypes, RALConsts,
  RALObjectJSON, RALObjectBinding,
  {$IFDEF FPC}
  RALfpHTTPServer;
  {$ELSE}
  RALIndyServer;
  {$ENDIF}

// Objects in the body: the route receives an object already read from the JSON (or
// form) and validated, and answers an object in the format of the Accept header
// (JSON, YAML or CSV). The basics of a server are in ConsoleApplication.
// Guides: wiki objetos and validacao. ObjectClientExample is the client of this one.

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  // the published properties are what goes in and out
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

  // a TRALObject: RAL calls the virtual Create, which makes the items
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

  TDemo = class
  private
    FItems: TCollection;
  public
    constructor Create;
    destructor Destroy; override;
    procedure CreateOrder(ARequest: TRALRequest; AResponse: TRALResponse; ABody: TObject);
    procedure ListItems(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

constructor TPedido.Create;
begin
  inherited Create;
  FItens := TCollection.Create(TItem);
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited;
end;

constructor TDemo.Create;
begin
  inherited Create;
  FItems := TCollection.Create(TItem);
end;

destructor TDemo.Destroy;
begin
  FItems.Free;
  inherited;
end;

procedure TDemo.CreateOrder(ARequest: TRALRequest; AResponse: TRALResponse;
  ABody: TObject);
var
  Order: TPedido;
  Item: TItem;
  I: Integer;
begin
  Order := TPedido(ABody); // read and validated; RAL frees it
  Order.Id := FItems.Count + 1;
  for I := 0 to Order.Itens.Count - 1 do
  begin
    Item := TItem(FItems.Add); // keep a copy of each item
    Item.Produto := TItem(Order.Itens.Items[I]).Produto;
    Item.Qtd := TItem(Order.Itens.Items[I]).Qtd;
    Item.Preco := TItem(Order.Itens.Items[I]).Preco;
  end;
  RALAnswerObject(ARequest, AResponse, HTTP_Created, Order);
end;

procedure TDemo.ListItems(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  RALAnswerObject(ARequest, AResponse, HTTP_OK, FItems);
end;

var
  Demo: TDemo;
  Server: TServer;
  Route: TRALRoute;
begin
  RALRegisterObjectClass(TPedido); // RAL creates the class by its name
  Demo := TDemo.Create;
  Server := TServer.Create(nil);
  try
    Server.Port := 8000;
    // 1. the property names go in camel case: cliente, email, itens
    RALObjectSettings.JSON.Naming := onCamel;

    // 2. the route reads the body into a TPedido and only then calls the handler
    Route := Server.CreateObjectRoute('pedidos', 'TPedido', Demo.CreateOrder,
      'Cria um pedido');
    Route.Allow([amPOST]);
    Route.ResponseClass := 'TPedido';

    // 3. the validation rules: a broken one is a 422 (problem+json, errors by field)
    // before the handler; a broken JSON is a 400
    Route.ValidationRules.AddRule('Cliente', vrRequired);
    Route.ValidationRules.AddRule('Cliente', vrMaxLength, '40');
    Route.ValidationRules.AddRule('Email', vrEmail);
    Route.ValidationRules.AddRule('Itens', vrRequired, '', 'o pedido precisa de itens');

    // 4. the answer follows the Accept header: JSON (default), YAML or CSV
    Server.CreateRoute('itens', Demo.ListItems, 'Todos os itens pedidos').Allow([amGET]);

    Server.Active := True;
    WriteLn('POST /pedidos, GET /itens on port 8000 (curl commands in the README)');
    WriteLn('Enter to stop...');
    ReadLn;
    Server.Active := False;
  finally
    Server.Free;
    Demo.Free;
  end;
end.
