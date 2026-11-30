program RALRoutingExample;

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

// Route patterns: typed and constrained parameter, optional part, wildcard and the
// QUERY method. The basics of a server are in ConsoleApplication. Guide: wiki
// rotas-avancadas. The groups and versions are in RouteGroupExample.

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  TDemo = class
  public
    procedure Product(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Orders(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Files(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Search(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Product(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'rota ' + ARequest.Query, rctTEXTPLAIN);
end;

procedure TDemo.Orders(ARequest: TRALRequest; AResponse: TRALResponse);
var
  Status: TRALParam;
begin
  // the optional part is a param only when the client sent it
  Status := ARequest.ParamByName('status');
  if Status = nil then
    AResponse.Answer(HTTP_OK, 'todos os pedidos', rctTEXTPLAIN)
  else
    AResponse.Answer(HTTP_OK, 'pedidos ' + Status.AsString, rctTEXTPLAIN);
end;

procedure TDemo.Files(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'arquivo: ' + ARequest.ParamByName('caminho').AsString,
    rctTEXTPLAIN);
end;

procedure TDemo.Search(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'busca por: ' + ARequest.RequestText, rctTEXTPLAIN);
end;

var
  Demo: TDemo;
  Server: TServer;
begin
  Demo := TDemo.Create;
  Server := TServer.Create(nil);
  try
    Server.Port := 8000;

    // 1. a typed param with a constraint: the id must be an integer from 1 to 9999,
    // and /produtos/abc or /produtos/0 is a 404 that never reaches the handler
    Server.CreateRoute('produtos/:id<int:range(1,9999)>', Demo.Product)
      .Allow([amGET]);

    // 2. an optional part (only at the end): /pedidos and /pedidos/abertos
    Server.CreateRoute('pedidos/:status?', Demo.Orders).Allow([amGET]);

    // 3. a wildcard takes the rest of the path: /arquivos/docs/manual.txt
    Server.CreateRoute('arquivos/*caminho', Demo.Files).Allow([amGET]);

    // 4. QUERY is a search with a body (GET with a body, safe and repeatable)
    Server.CreateRoute('busca', Demo.Search).Allow([amQUERY]);

    Server.Active := True;
    WriteLn('http://localhost:8000/produtos/7');
    WriteLn('http://localhost:8000/pedidos  and  /pedidos/abertos');
    WriteLn('http://localhost:8000/arquivos/docs/manual.txt');
    WriteLn('curl -X QUERY -d ''cidade=Recife'' http://localhost:8000/busca');
    WriteLn('Enter to stop...');
    ReadLn;
    Server.Active := False;
  finally
    Server.Free;
    Demo.Free;
  end;
end.
