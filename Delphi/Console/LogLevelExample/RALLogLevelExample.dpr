program RALLogLevelExample;

{ The level of a log line: TRALLogPlugin takes the messages of the application
  with a level, gives one to each request, and Level says up to which one is
  written. The log of the requests alone is in LogExample; the server runs in
  memory (InProc), with no port. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALObservability;

type
  TApp = class
    Log: TRALLogPlugin;
    procedure Order(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Order(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 3. a handler writes its own lines, with the level it wants
  Log.Log(llDebug, 'order %d: reading the stock', [42]);
  Log.Log(llWarning, 'order %d: only %d in stock', [42, 1]);
  AResponse.Answer(HTTP_OK, 'order 42', rctTEXTPLAIN);
end;

procedure CallServer(AClient: TRALClient; const ARoute: StringRAL);
var
  vResp: TRALResponse;
begin
  vResp := nil;
  AClient.Get(ARoute, vResp);
  FreeAndNil(vResp);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vApp: TApp;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vApp := TApp.Create;
  vApp.Log := TRALLogPlugin.Create(nil);
  try
    // 1. the log: text lines on the console, up to llInfo (the default): critical,
    //    error, warning and info are written, verbose and debug are not
    vApp.Log.Format := lfText;
    vApp.Log.Console := True;
    vApp.Log.Level := llInfo;
    vApp.Log.Server := vServer;

    // 2. a message of the application, in or out of a request
    vApp.Log.Log(llInfo, 'starting');

    vServer.ServerName := 'loglevel';
    vServer.CreateRoute('order', vApp.Order).Allow([amGET]);
    vServer.Active := True;
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://loglevel';

    // 4. the level of a request comes from its status: 200 is info, 404 is a
    //    warning, 500 is an error
    CallServer(vClient, 'order');
    CallServer(vClient, 'missing');

    // 5. another Level at any time: now the debug line shows too
    vApp.Log.Level := llDebug;
    CallServer(vClient, 'order');
  finally
    // 6. freeing the plugin writes what is still queued
    vApp.Log.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
