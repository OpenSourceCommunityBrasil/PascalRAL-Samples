program RALApiExportExample;
{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALRoutes,
  RALJson, RALInProc, RALSwaggerModule, RALSwaggerExporter, RALPostmanExporter;

// The description of an API written to files: OpenAPI (for Swagger UI, code
// generators) and a Postman collection. No server runs: the routes are enough.

type
  TShop = class
    procedure Products(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Add(ARequest: TRALRequest; AResponse: TRALResponse);
    // 1. The API: routes with a description are what the documents show
    procedure Build(AServer: TRALServer);
  end;

procedure TShop.Products(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, '[]', rctAPPLICATIONJSON);
end;

procedure TShop.Add(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_Created, '{}', rctAPPLICATIONJSON);
end;

procedure TShop.Build(AServer: TRALServer);
begin
  AServer.CreateRoute('products', Products, 'List the products')
    .Allow([amGET]);
  AServer.CreateRoute('products/add', Add, 'Add a product')
    .Allow([amPOST]);
end;

// Reads the file back as JSON and counts the entries of the member AName
procedure ReadBack(const AFile, AName: string);
var
  vStream: TFileStream;
  vJSON, vMember: TRALJSON;
  vCount: Integer;
begin
  vStream := TFileStream.Create(AFile, fmOpenRead or fmShareDenyWrite);
  try
    vJSON := TRALJSON.ParseJSON(vStream);
    try
      vMember := vJSON.AsObject.Get(AName);
      if vMember is TRALJSONArray then
        vCount := TRALJSONArray(vMember).Count
      else
        vCount := TRALJSONObject(vMember).Count;
      WriteLn(AFile, ': valid JSON, ', vStream.Size, ' bytes, ', AName, ' has ',
        vCount, ' entries');
    finally
      vJSON.Free;
    end;
  finally
    vStream.Free;
  end;
end;

var
  Server: TRALInProcServer;
  Swagger: TRALSwaggerModule;
  OpenAPI: TRALSwaggerExporter;
  Postman: TRALPostmanExporter;
  Shop: TShop;
begin
  Server := TRALInProcServer.Create(nil);
  Swagger := TRALSwaggerModule.Create(nil);
  OpenAPI := TRALSwaggerExporter.Create;
  Postman := TRALPostmanExporter.Create;
  Shop := TShop.Create;
  try
    Shop.Build(Server);
    Swagger.Server := Server;
    Swagger.Title := 'Shop API';
    Swagger.SystemVersion := '1.0';

    // 2. OpenAPI: the same document /swagger serves, in a file
    OpenAPI.SwaggerModule := Swagger;
    OpenAPI.ExportToFile(Server, 'openapi.json');

    // 3. Postman: a collection with one request per route and method
    Postman.ExportToFile(Server, 'postman.json');

    // 4. Read both back: they are JSON
    ReadBack('openapi.json', 'paths');
    ReadBack('postman.json', 'item');
  finally
    Shop.Free;
    Postman.Free;
    OpenAPI.Free;
    Swagger.Free;
    Server.Free;
  end;
end.
