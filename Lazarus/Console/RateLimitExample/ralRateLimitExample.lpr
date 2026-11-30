program ralRateLimitExample;

{ Rate limit: TRALRateLimitPlugin counts the requests of each client (by IP)
  in a window and answers 429 with Retry-After past the limit. The basics of a
  server are in ConsoleApplication; here the server runs in memory (InProc). }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALTraffic, RALParams;

type
  TApp = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vLimit: TRALRateLimitPlugin;
  vApp: TApp;
  vResp: TRALResponse;
  vParam: TRALParam;
  i: Integer;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vLimit := TRALRateLimitPlugin.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'limit';
    vServer.CreateRoute('ping', vApp.Ping).Allow([amGET]);

    // 1. three requests per minute for each IP
    vLimit.Limit := 3;
    vLimit.Window := 60000;
    vLimit.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://limit';

    // 2. the fourth request is refused: 429 and how long to wait
    for i := 1 to 4 do
    begin
      vResp := nil;
      vClient.Get('ping', vResp);
      try
        Write('request ', i, ': ', vResp.StatusCode);
        vParam := vResp.Params.GetKind['Retry-After', rpkHEADER];
        if vParam <> nil then
          Write('  Retry-After: ', string(vParam.AsString));
        WriteLn;
      finally
        vResp.Free;
      end;
    end;
  finally
    vLimit.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
