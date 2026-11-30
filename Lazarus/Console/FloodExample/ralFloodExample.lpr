program ralFloodExample;

{ Blocks an address that sends requests too close together. The basics of a
  server are in ConsoleApplication; here only the plugin and a probe. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALSecurity;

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
begin
  vResp := nil;
  AClient.Get('ping', vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode);
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vFlood: TRALFloodPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'flood';
    vServer.CreateRoute('ping', vDemo.Ping);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://flood';

    // 1. Two requests of the same address closer than Interval (ms): the
    //    second is refused (403).
    vFlood := TRALFloodPlugin.Create(vServer);
    vFlood.Interval := 300;
    vFlood.Server := vServer;
    vServer.Active := True;
    Probe(vClient, 'first request');
    Probe(vClient, 'right after it');

    // 2. Waiting out the Interval, the address is a normal client again.
    Sleep(400);
    Probe(vClient, 'after 400 ms');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
