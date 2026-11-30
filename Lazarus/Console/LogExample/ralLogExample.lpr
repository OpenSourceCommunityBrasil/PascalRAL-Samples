program ralLogExample;

{ Access log: TRALLogPlugin writes one line per request, with the status, the
  bytes and the time of the answer. The basics of a server are in
  ConsoleApplication; here the server runs in memory (InProc), with no port. }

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
    procedure Hello(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Hello(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello', rctTEXTPLAIN);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vLog: TRALLogPlugin;
  vApp: TApp;
  vResp: TRALResponse;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vLog := TRALLogPlugin.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'log';
    vServer.CreateRoute('hello', vApp.Hello).Allow([amGET]);

    // 1. the plugin: one JSON line per request, written to the console
    vLog.Format := lfJSON;
    vLog.Console := True;
    vLog.Server := vServer;
    vServer.Active := True;

    // 2. a call that works and one with no route: both are logged
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://log';
    vResp := nil;
    vClient.Get('hello', vResp);
    FreeAndNil(vResp);
    vClient.Get('missing', vResp);
    FreeAndNil(vResp);
  finally
    // 3. a thread of the log writes the lines: freeing the plugin writes
    //    what is still queued before the program ends
    vLog.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
