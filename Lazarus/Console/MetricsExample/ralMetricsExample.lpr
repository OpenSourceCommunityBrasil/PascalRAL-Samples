program ralMetricsExample;

{ Metrics: TRALMetricsPlugin answers /metrics in the Prometheus text format,
  with the requests by method, route and status, their duration and how many
  are in flight. The route is the pattern (/users/:id), never the URL, so there
  is not one series per id. The basics of a server are in ConsoleApplication;
  here the server runs in memory (InProc). }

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
    procedure User(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.User(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'a user', rctTEXTPLAIN);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vMetrics: TRALMetricsPlugin;
  vApp: TApp;
  vResp: TRALResponse;
  vLines: TStringList;
  i: Integer;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vMetrics := TRALMetricsPlugin.Create(nil);
  vApp := TApp.Create;
  vLines := TStringList.Create;
  try
    vServer.ServerName := 'metrics';
    vServer.CreateRoute('users/:id', vApp.User).Allow([amGET]);

    // 1. the plugin answers /metrics (Path changes it)
    vMetrics.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://metrics';

    // 2. some traffic: two ids, one route
    vResp := nil;
    vClient.Get('users/7', vResp);
    FreeAndNil(vResp);
    vClient.Get('users/8', vResp);
    FreeAndNil(vResp);

    // 3. what Prometheus would scrape: the counter has one series for both ids
    vClient.Get('metrics', vResp);
    try
      vLines.Text := string(vResp.ResponseText);
      for i := 0 to vLines.Count - 1 do
        if Pos('ral_http_requests_total{', vLines[i]) = 1 then
          WriteLn(vLines[i]);
    finally
      vResp.Free;
    end;
  finally
    vLines.Free;
    vMetrics.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
