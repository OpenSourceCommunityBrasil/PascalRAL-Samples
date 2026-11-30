program ralRouteGroupExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALServer, RALRoutes, RALRequest, RALResponse, RALTypes, RALConsts, RALMIMETypes,
  RALParams,
  {$IFDEF FPC}
  RALfpHTTPServer;
  {$ELSE}
  RALIndyServer;
  {$ENDIF}

// Route groups: a prefix and an event shared by several routes (here a guard that
// asks for a header), and API versions, the same path on two routes. The basics of a
// server are in ConsoleApplication, the route patterns in RoutingExample.
// Guide: wiki rotas-avancadas.

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  TDemo = class
  public
    procedure CheckKey(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Report(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure CustomersV1(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure CustomersV2(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.CheckKey(ARequest: TRALRequest; AResponse: TRALResponse);
var
  Key: TRALParam;
begin
  // a status of 400 or more here ends the request: the route does not run
  Key := ARequest.Params.GetKind['X-Chave', rpkHEADER];
  if (Key = nil) or (Key.AsString <> 'segredo') then
    AResponse.Answer(403, 'chave errada', rctTEXTPLAIN);
end;

procedure TDemo.Report(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'rota ' + ARequest.Query, rctTEXTPLAIN);
end;

procedure TDemo.CustomersV1(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, '[{"nome":"Ana"}]', rctAPPLICATIONJSON);
end;

procedure TDemo.CustomersV2(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, '{"itens":[{"nome":"Ana"}],"total":1}', rctAPPLICATIONJSON);
end;

var
  Demo: TDemo;
  Server: TServer;
  Group: TRALRouteGroup;
begin
  Demo := TDemo.Create;
  Server := TServer.Create(nil);
  try
    Server.Port := 8000;

    // 1. a group: the prefix goes before the route, and OnBeforeExecute runs before
    // every route of the group
    Group := Server.RouteGroups.AddGroup('admin', '/admin');
    Group.Description.Text := 'Rotas administrativas';
    Group.OnBeforeExecute := Demo.CheckKey;

    // 2. a route joins the group by its name: /admin/relatorio
    Server.CreateRoute('relatorio', Demo.Report).InGroup('admin');

    // 3. versions: the version comes from the path (/v1/clientes, /v2/clientes) and
    // each route says which one it answers; the old one is marked as deprecated
    // (header Deprecation)
    Server.ApiVersioning.Enabled := True;
    Server.ApiVersioning.Default := '1';
    Server.ApiVersioning.Deprecated.Text := '1';
    Server.CreateRoute('clientes', Demo.CustomersV1).Versions := '1';
    Server.CreateRoute('clientes', Demo.CustomersV2).Versions := '2';

    Server.Active := True;
    WriteLn('http://localhost:8000/admin/relatorio  (header X-Chave: segredo)');
    WriteLn('http://localhost:8000/v1/clientes  and  /v2/clientes');
    WriteLn('Enter to stop...');
    ReadLn;
    Server.Active := False;
  finally
    Server.Free;
    Demo.Free;
  end;
end.
