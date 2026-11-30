program ralPathTraversalExample;

{ TRALPathTraversalPlugin: refuses (403) a path that tries to climb out of
  its folder in a way the server cannot resolve safely. The basics of a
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
    procedure Files(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Files(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // ARequest.Query is the path as the server received it
  AResponse.Answer(HTTP_OK, ARequest.Query, rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
begin
  vResp := nil;
  AClient.Get(APath, vResp);
  try
    if vResp.StatusCode = HTTP_OK then
      WriteLn(APath, ' -> ', vResp.StatusCode, ' (the server saw ',
        vResp.ResponseText, ')')
    else
      WriteLn(APath, ' -> ', vResp.StatusCode);
  finally
    FreeAndNil(vResp);
  end;
end;

procedure ProbeAll(AClient: TRALClient);
begin
  Probe(AClient, 'files/readme.txt');         // a normal request
  Probe(AClient, 'files/a/../b.txt');         // the plain ../ of RFC 3986
  Probe(AClient, 'files/%2e%2e/secret.txt');  // the same climb, encoded
  Probe(AClient, 'files/..\secret.txt');      // with a backslash
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vPlugin: TRALPathTraversalPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'paths';
    vServer.CreateRoute('files', vDemo.Files).AllowURIParams := True;
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://paths';
    vServer.Active := True;

    WriteLn('-- no plugin');
    ProbeAll(vClient);

    // 1. The plugin refuses with 403 the climbs FixRoute cannot resolve.
    //    The plain a/../b was already resolved, so it passes as /b.
    vPlugin := TRALPathTraversalPlugin.Create(vServer);
    vPlugin.Server := vServer;
    WriteLn('-- with TRALPathTraversalPlugin');
    ProbeAll(vClient);
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
