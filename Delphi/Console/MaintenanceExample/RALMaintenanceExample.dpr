program RALMaintenanceExample;

{ Maintenance mode turned on and off while the server runs. The basics of a server
  are in ConsoleApplication; here only the plugin and a probe. }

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
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
  vParam: TRALParam;
begin
  vResp := nil;
  AClient.Get('ping', vResp);
  try
    Write(AWhat, ' -> ', vResp.StatusCode);
    vParam := vResp.Params.GetKind['Retry-After', rpkHEADER];
    if vParam <> nil then
      Write(', Retry-After: ', string(vParam.AsString));
    WriteLn;
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vMaintenance: TRALMaintenancePlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'maintenance';
    vServer.CreateRoute('ping', vDemo.Ping);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://maintenance';

    // 1. The plugin starts off: the server answers as usual.
    vMaintenance := TRALMaintenancePlugin.Create(vServer);
    vMaintenance.Message := 'Back in a few minutes';
    vMaintenance.RetryAfter := 120;
    vMaintenance.Server := vServer;
    vServer.Active := True;
    Probe(vClient, 'maintenance off');

    // 2. Active := True answers 503 with Retry-After; AllowIPs and AllowPaths
    //    keep a door open for the team and the health check.
    vMaintenance.Active := True;
    Probe(vClient, 'maintenance on');

    // 3. And back, without restarting the server.
    vMaintenance.Active := False;
    Probe(vClient, 'maintenance off again');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
