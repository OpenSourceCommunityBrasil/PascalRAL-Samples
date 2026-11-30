program ralForwardedExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALForwarded;

// The client's real address behind a proxy with PascalRAL (package
// RALPluginForwardedPackage). Behind NGINX, a cloud balancer or RAL's own proxy every
// request seems to come from the proxy; TRALForwardedPlugin puts in ClientInfo.IP the
// address the proxy reports, and only for a request that comes from a proxy you trust.
// Here the "proxy" is the client of this program, on the same machine (loopback), which
// writes the X-Forwarded-For header by hand. The basics of a server are in ConsoleApplication.

type
  TDemo = class
  public
    procedure WhoAmI(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.WhoAmI(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // ClientInfo.IP is the client, not the proxy, thanks to the plugin
  AResponse.Answer(HTTP_OK, ARequest.ClientInfo.IP, rctTEXTPLAIN);
end;

procedure Ask(AClient: TRALClient; const AForwardedFor: string);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  if AForwardedFor <> '' then
    AClient.Request.AddHeader('X-Forwarded-For', StringRAL(AForwardedFor));
  AClient.Get('whoami', vResp);
  try
    WriteLn(Format('X-Forwarded-For: %-26s -> IP seen: %s',
      [AForwardedFor, string(vResp.ResponseText)]));
  finally
    vResp.Free;
  end;
end;

var
  FDemo: TDemo;
  FServer: TRALServer;
  FForwarded: TRALForwardedPlugin;
  FClient: TRALClient;
begin
  FDemo := TDemo.Create;
  FServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  FForwarded := TRALForwardedPlugin.Create(nil);
  FClient := TRALClient.Create(nil);
  try
    FServer.Port := 0; // any free port
    FServer.CreateRoute('whoami', FDemo.WhoAmI).Allow([amGET]);

    // 1. who is a trusted proxy: addresses or networks, one per line
    //    ('loopback' is 127.0.0.0/8 and ::1; 'private' adds the private networks)
    FForwarded.TrustedProxies.Text := 'loopback';
    // 2. link the plugin to the server; it runs before any other plugin judges the address
    FForwarded.Server := FServer;
    FServer.Active := True;

    FClient.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    FClient.BaseURL.Text := StringRAL('http://127.0.0.1:' + IntToStr(FServer.BoundPort));
    // 3. no header: the address is the peer's. With the header, from a trusted peer,
    //    it is the client's. The chain is read from the right, so a forged left part
    //    (1.2.3.4) is never taken for the client
    Ask(FClient, '');
    Ask(FClient, '203.0.113.9');
    Ask(FClient, '1.2.3.4, 203.0.113.9');
    FServer.Active := False;
  finally
    FClient.Free;
    FForwarded.Free;
    FServer.Free;
    FDemo.Free;
  end;
end.
