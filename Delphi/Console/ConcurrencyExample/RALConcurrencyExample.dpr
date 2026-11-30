program RALConcurrencyExample;

{ Caps the requests served at once (503 + Retry-After). The basics of a server are
  in ConsoleApplication; here only the plugin, a slow route and a probe. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALConcurrency, RALParams;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Slow(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

  { a client that keeps the only slot busy while the main thread asks }
  TSlowCall = class(TThread)
  protected
    procedure Execute; override;
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TDemo.Slow(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  Sleep(800);
  AResponse.Answer(HTTP_OK, 'done', rctTEXTPLAIN);
end;

procedure TSlowCall.Execute;
var
  vClient: TRALClient;
  vResp: TRALResponse;
begin
  vClient := TRALClient.Create(nil);
  try
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://concurrency';
    vResp := nil;
    vClient.Get('slow', vResp);
    FreeAndNil(vResp);
  finally
    vClient.Free;
  end;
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
  vGate: TRALConcurrencyPlugin;
  vSlow: TSlowCall;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'concurrency';
    vServer.CreateRoute('ping', vDemo.Ping);
    vServer.CreateRoute('slow', vDemo.Slow);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://concurrency';

    // 1. Only MaxConcurrent requests run at once; another waits up to
    //    MaxQueueWait ms for a slot, then gets 503 with Retry-After seconds.
    vGate := TRALConcurrencyPlugin.Create(vServer);
    vGate.MaxConcurrent := 1;
    vGate.MaxQueueWait := 100;
    vGate.RetryAfter := 2;
    vGate.Server := vServer;
    vServer.Active := True;

    // 2. While the slow request holds the only slot, a normal one is refused.
    vSlow := TSlowCall.Create(False);
    try
      Sleep(200);
      Probe(vClient, 'while /slow runs');
      vSlow.WaitFor;
    finally
      vSlow.Free;
    end;

    // 3. The slot is back once the slow request ends.
    Probe(vClient, 'after /slow ended');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
