program ralinproctestexample;

{ An integration test without a port: the application's server runs in memory
  and a TRALClient reaches it through inproc://shop. Routes, plugins and modules
  run as over the network. The same works inside DUnitX, DUnit or fpcunit.
  The basics of a server are in ConsoleApplication. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc;

type
  { the application under test }
  TShop = class
    procedure Products(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TShop.Products(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, '[{"id":1,"name":"Coffee"}]', rctAPPLICATIONJSON);
end;

var
  gFailures: Integer;

procedure Check(ACondition: Boolean; const AName: string);
begin
  if ACondition then
    WriteLn('ok    ', AName)
  else
  begin
    WriteLn('FAIL  ', AName);
    Inc(gFailures);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vResp: TRALResponse;
  vShop: TShop;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vShop := TShop.Create;
  try
    // 1. the server: a name instead of a port, then the routes as usual
    vServer.ServerName := 'shop';
    vServer.CreateRoute('products', vShop.Products).Allow([amGET]);
    vServer.Active := True;

    // 2. the client: the InProc engine and an inproc:// address
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://shop';

    // 3. call and check, as in any test
    vResp := nil;
    vClient.Get('products', vResp);
    try
      Check(vResp.StatusCode = HTTP_OK, 'GET products: 200');
      Check(Pos('Coffee', string(vResp.ResponseText)) > 0, 'the list came');
    finally
      FreeAndNil(vResp);
    end;

    vClient.Get('nothing', vResp);
    try
      Check(vResp.StatusCode = 404, 'GET nothing: 404');
    finally
      FreeAndNil(vResp);
    end;

    vClient.Delete('products', vResp);
    try
      Check(vResp.StatusCode = 405, 'DELETE products: 405');
    finally
      FreeAndNil(vResp);
    end;
  finally
    vShop.Free;
    vClient.Free;
    vServer.Free;
  end;
  if gFailures > 0 then
    ExitCode := 1;
end.
