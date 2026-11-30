program ralHttpsRedirectExample;

{ HTTP answering 301 to the HTTPS address. The basics of a server are in
  ConsoleApplication; here only the plugin and a probe that does not follow redirects. }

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

procedure Probe(AClient: TRALClient; const AWhat, AScheme: string);
var
  vResp: TRALResponse;
  vParam: TRALParam;
begin
  AClient.Request.Clear;
  if AScheme <> '' then
    AClient.Request.AddHeader('X-Forwarded-Proto', StringRAL(AScheme));
  vResp := nil;
  AClient.Get('ping?lang=en', vResp);
  try
    Write(AWhat, ' -> ', vResp.StatusCode);
    vParam := vResp.Params.GetKind['Location', rpkHEADER];
    if vParam <> nil then
      Write(', Location: ', string(vParam.AsString));
    vParam := vResp.Params.GetKind['Strict-Transport-Security', rpkHEADER];
    if vParam <> nil then
      Write(', HSTS: ', string(vParam.AsString));
    WriteLn;
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vRedirect: TRALHttpsRedirectPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'localhost';
    vServer.CreateRoute('ping', vDemo.Ping);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://localhost';
    // the probe shows the answer: it does not follow the redirect
    vClient.MaxRedirects := 0;

    // 1. A request that did not come over TLS is answered 301 (308 for a
    //    method other than GET) with the same address in https.
    vRedirect := TRALHttpsRedirectPlugin.Create(vServer);
    vRedirect.HttpsPort := 8443;
    vRedirect.HstsMaxAge := 3600;
    // 2. Behind a proxy that ends TLS, X-Forwarded-Proto says what the client used.
    vRedirect.TrustForwardedProto := True;
    vRedirect.Server := vServer;
    vServer.Active := True;

    Probe(vClient, 'plain http', '');
    Probe(vClient, 'proxy says https', 'https');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
