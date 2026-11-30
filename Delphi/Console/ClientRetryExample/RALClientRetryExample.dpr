program RALClientRetryExample;

{ Client retry: TRALClient.Retry repeats a call when the answer is a status of
  RetryOn (408, 429, 502, 503, 504 by default), waiting Delay between the
  attempts or the server's Retry-After. Only idempotent methods (GET, PUT,
  DELETE...) are repeated. The basics of a server are in ConsoleApplication;
  here the server runs in memory (InProc) and fails twice out of three. }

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
  TApp = class
    FCalls: Integer;
    procedure Flaky(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Flaky(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  Inc(FCalls);
  if FCalls mod 3 <> 0 then
    AResponse.AnswerError(HTTP_ServiceUnavailable, 'try again')
  else
    AResponse.Answer(HTTP_OK, 'it worked', rctTEXTPLAIN);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vApp: TApp;
  vResp: TRALResponse;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'flaky';
    vServer.CreateRoute('flaky', vApp.Flaky).Allow([amGET]);
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://flaky';

    // 1. by default a call is made once: the 503 comes back
    vResp := nil;
    vClient.Get('flaky', vResp);
    WriteLn('without Retry: ', vResp.StatusCode, ' after ', vApp.FCalls, ' call');
    FreeAndNil(vResp);

    // 2. up to 3 attempts, 50 ms apart: the third one works
    vClient.Retry.MaxAttempts := 3;
    vClient.Retry.Delay := 50;
    vClient.Get('flaky', vResp);
    try
      WriteLn('with Retry: ', vResp.StatusCode, ' ', string(vResp.ResponseText),
        ' after ', vApp.FCalls - 1, ' more calls');
    finally
      vResp.Free;
    end;
  finally
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
