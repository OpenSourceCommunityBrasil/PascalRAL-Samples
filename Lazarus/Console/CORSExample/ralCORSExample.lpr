program ralCORSExample;

{ CORS: the headers that tell a browser which other sites may call this API. The
  basics of a server are in ConsoleApplication; here only the plugin and a probe. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALParams, RALCORS;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure Header(AResponse: TRALResponse; const AName: string);
var
  vParam: TRALParam;
begin
  vParam := AResponse.Params.GetKind[StringRAL(AName), rpkHEADER];
  if vParam <> nil then
    WriteLn('   ', AName, ': ', string(vParam.AsString))
  else
    WriteLn('   ', AName, ': (none)');
end;

procedure Probe(AClient: TRALClient; AMethod: TRALMethod; const AMethodName, AOrigin: string);
var
  vResp: TRALResponse;
begin
  AClient.Request.Params.ClearParams;
  AClient.Request.AddHeader('Origin', StringRAL(AOrigin));
  if AMethod = amOPTIONS then
    AClient.Request.AddHeader('Access-Control-Request-Method', 'GET');
  vResp := nil;
  AClient.Execute('ping', AMethod, vResp);
  try
    WriteLn(AMethodName, ' from ', AOrigin, ' -> ', vResp.StatusCode);
    Header(vResp, 'Access-Control-Allow-Origin');
    Header(vResp, 'Access-Control-Allow-Methods');
    Header(vResp, 'Access-Control-Max-Age');
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vCORS: TRALCORSPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'cors';
    // the plugin writes its headers only on a route that takes OPTIONS (the preflight)
    vServer.CreateRoute('ping', vDemo.Ping).Allow([amGET, amOPTIONS]);

    // 1. The plugin answers for the sites in AllowOrigin (blanks or commas; '*' is anyone)
    vCORS := TRALCORSPlugin.Create(vServer);
    vCORS.Options.AllowOrigin := 'https://app.example.com https://admin.example.com';
    vCORS.Options.MaxAge := 600;
    vCORS.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://cors';

    // 2. The preflight: the browser asks with OPTIONS before a cross-site call
    Probe(vClient, amOPTIONS, 'OPTIONS', 'https://app.example.com');
    // 3. An origin that is not in the list gets no Access-Control-* header
    Probe(vClient, amOPTIONS, 'OPTIONS', 'https://evil.example.net');
    // 4. A normal GET from a listed origin carries the allow-origin header too
    Probe(vClient, amGET, 'GET', 'https://admin.example.com');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
