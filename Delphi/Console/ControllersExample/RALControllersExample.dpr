program RALControllersExample;

{$APPTYPE CONSOLE}

uses
  Classes, SysUtils, Generics.Collections,
  RALTypes, RALConsts, RALResponse, RALServer, RALIndyServer,
  RALObjectJSON, RALObjectRTTI, RALControllers;

// Controllers by attributes (Delphi 2010 and later; FPC 3.2 has no attributes, so
// there is no Lazarus version: ObjectsExample does the same with routes): the routes
// come from the methods of a class. The basics of a server are in ConsoleApplication.
// Guide: wiki controllers.

type
  // validated by attributes: a broken rule is a 422
  TProduto = class(TRALObject)
  private
    FId: Integer;
    FNome: string;
    FPreco: Double;
  published
    property Id: Integer read FId write FId;
    [Required, MaxLength(40)]
    property Nome: string read FNome write FNome;
    [Range(0, 100000)]
    property Preco: Double read FPreco write FPreco;
  end;

  // the exception of a product that does not exist; the ExceptionMap makes it a 404
  ENotFound = class(Exception);

  // 1. the class names the base path and each method its verb and path
  [Path('/produtos')]
  TProdutoController = class(TRALObject)
  public
    [GET]
    function List([FromQuery('nome')] AFilter: string): TObjectList<TProduto>;
    [GET('/{id}')]
    function Find(id: Integer): TProduto;
    [POST]
    function Add(AProduto: TProduto; AResponse: TRALResponse): TProduto;
    [DELETE('/{id}')]
    procedure Remove(id: Integer);
  end;

var
  Store: TObjectList<TProduto>;

function Clone(AProduto: TProduto): TProduto;
begin
  Result := TProduto.Create;
  Result.Id := AProduto.Id;
  Result.Nome := AProduto.Nome;
  Result.Preco := AProduto.Preco;
end;

// 2. the query comes by [FromQuery]; the list that is returned is written as JSON
// and freed by RAL after the answer
function TProdutoController.List(AFilter: string): TObjectList<TProduto>;
var
  Product: TProduto;
begin
  Result := TObjectList<TProduto>.Create(True);
  for Product in Store do
    if (AFilter = '') or (Pos(LowerCase(AFilter), LowerCase(Product.Nome)) > 0) then
      Result.Add(Clone(Product));
end;

// 3. {id} in the path comes in the parameter of the same name
function TProdutoController.Find(id: Integer): TProduto;
var
  Product: TProduto;
begin
  for Product in Store do
    if Product.Id = id then
      Exit(Clone(Product));
  raise ENotFound.CreateFmt('produto %d', [id]);
end;

// 4. an object parameter is the body, read and validated before the call
function TProdutoController.Add(AProduto: TProduto; AResponse: TRALResponse): TProduto;
begin
  AProduto.Id := Store.Count + 1;
  Store.Add(Clone(AProduto));
  AResponse.StatusCode := HTTP_Created;
  Result := Clone(AProduto);
end;

procedure TProdutoController.Remove(id: Integer);
var
  I: Integer;
begin
  for I := Store.Count - 1 downto 0 do
    if Store[I].Id = id then
      Store.Delete(I);
end;

var
  Server: TRALServer;
  Module: TRALControllerModule;
begin
  Store := TObjectList<TProduto>.Create(True);
  Server := TRALIndyServer.Create(nil);
  try
    Server.Port := 8000;
    // 5. the exception class becomes a status
    Server.ExceptionMap.AddMapping('ENotFound', 404);
    // 6. the module creates the routes of the controller and links to the server
    Module := TRALControllerModule.Create(Server);
    Module.RegisterController(TProdutoController);
    Module.Server := Server;
    Server.Active := True;
    WriteLn('/produtos on port 8000 (curl commands in the README)');
    WriteLn('Enter to stop...');
    ReadLn;
    Server.Active := False;
  finally
    Server.Free;
    Store.Free;
  end;
end.
