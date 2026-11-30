program raloperationsexample;

{ Health: TRALHealthPlugin answers /health/live (the process is up: the
  orchestrator decides whether to restart it) and /health/ready (runs the
  checks: 200 when all pass, 503 when one fails: the load balancer decides
  whether to send requests). The basics of a server are in ConsoleApplication;
  here the server runs in memory (InProc). The other operation plugins have an
  example each: LogExample, ProblemJsonExample, RateLimitExample,
  ResponseCacheExample, MetricsExample, TraceExample, ClientRetryExample. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALServer, RALResponse, RALClient,
  RALInProc, RALObservability;

type
  TApp = class
    FDatabaseUp: Boolean;
    procedure CheckDatabase(ACheck: TRALHealthCheck; var AHealthy: Boolean;
      var AOutput: StringRAL);
  end;

procedure TApp.CheckDatabase(ACheck: TRALHealthCheck; var AHealthy: Boolean;
  var AOutput: StringRAL);
begin
  // in a real server: ping the database, an external service, the disk
  AHealthy := FDatabaseUp;
  if not AHealthy then
    AOutput := 'database is down';
end;

procedure Probe(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
begin
  vResp := nil;
  AClient.Get(APath, vResp);
  try
    WriteLn(APath, ' -> ', vResp.StatusCode, '  ', string(vResp.ResponseText));
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vHealth: TRALHealthPlugin;
  vApp: TApp;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vHealth := TRALHealthPlugin.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'health';
    vApp.FDatabaseUp := True;

    // 1. the plugin and one check; /health/live needs none
    vHealth.Checks.AddCheck('database', vApp.CheckDatabase);
    vHealth.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://health';

    // 2. everything works: both answer 200
    Probe(vClient, 'health/live');
    Probe(vClient, 'health/ready');

    // 3. the check fails: ready is 503, live stays 200
    vApp.FDatabaseUp := False;
    Probe(vClient, 'health/live');
    Probe(vClient, 'health/ready');
  finally
    vHealth.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
