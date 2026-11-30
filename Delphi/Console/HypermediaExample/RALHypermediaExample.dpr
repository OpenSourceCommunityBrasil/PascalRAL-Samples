program RALHypermediaExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMIMETypes, RALRequest, RALResponse, RALClient, RALInProc, RALHypermedia;

// Hypermedia with PascalRAL (package RALModuleHypermediaPackage), on the InProc engine
// (no port opened): the route /clientes/:id answers plain JSON, and
// TRALHypermediaPlugin turns the same answer into HAL, JSON:API or an HTML page by
// the Accept header the client sends, with the links listed for the resource.

type
  TDemo = class
  public
    procedure Customer(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Customer(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(200, StringRAL('{"id":' + string(ARequest.ParamByName('id').AsString) +
    ',"nome":"Ana","cidade":"Recife"}'), rctAPPLICATIONJSON);
end;

var
  FDemo: TDemo;
  FServer: TRALInProcServer;
  FPlugin: TRALHypermediaPlugin;
  FResource: TRALHypermediaResource;
  FClient: TRALClient;
  FResp: TRALResponse;
  FAccept: string;
begin
  FDemo := TDemo.Create;
  FServer := TRALInProcServer.Create(nil);
  FPlugin := TRALHypermediaPlugin.Create(nil);
  FClient := TRALClient.Create(nil);
  try
    FServer.ServerName := 'loja';
    // 1. a plain route that answers JSON, knowing nothing about HAL or HTML
    FServer.CreateRoute('clientes/:id', FDemo.Customer, 'one customer');
    // 2. describe the resource: the path it applies to, its type name and title
    FResource := FPlugin.Resources.Add;
    FResource.Path := 'clientes/:id';
    FResource.ResourceType := 'clientes';
    FResource.Title := 'Cliente';
    // 3. the links to list in every format (name=template)
    FResource.Links.Add('pedidos=/clientes/{id}/pedidos');
    // 4. link the plugin to the server; the format now follows the Accept header
    FPlugin.Server := FServer;
    FServer.Active := True;
    FClient.EngineType := 'InProc';
    FClient.BaseURL.Text := 'inproc://loja';
    // 5. ask the same route in four formats
    for FAccept in ['application/json', 'application/hal+json', 'application/vnd.api+json',
      'text/html'] do
    begin
      FClient.Request.Clear;
      FClient.Request.AddHeader('Accept', StringRAL(FAccept));
      FClient.Get('clientes/7', FResp);
      try
        WriteLn('Accept: ', FAccept);
        WriteLn('  ', string(FResp.ContentType));
        WriteLn('  ', StringReplace(string(FResp.ResponseText), #10, #10'  ', [rfReplaceAll]));
      finally
        FResp.Free;
      end;
    end;
    FServer.Active := False;
  finally
    FClient.Free;
    FPlugin.Free;
    FServer.Free;
    FDemo.Free;
  end;
end.
