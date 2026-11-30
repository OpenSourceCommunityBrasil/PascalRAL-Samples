program RALSelfSignedExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils{$IFNDEF FPC}, System.IOUtils{$ENDIF},
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient{$ELSE}RALIndyServer, RALIndyClient{$ENDIF},
  RALSelfSigned;

// HTTPS with no certificate to buy or to make by hand: RALSelfSigned creates one
// (pure Pascal, no openssl command) when the server starts. The client does not
// trust a certificate nobody vouches for; it trusts the fingerprint it was told.
// The engine needs the OpenSSL libraries to serve and call https (the basics of
// a server are in ConsoleApplication).

type
  TDemo = class
    procedure Hello(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Hello(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello over https', rctTEXTPLAIN);
end;

procedure Call(AClient: TRALClient; const ATitle: string);
var
  vResponse: TRALResponse;
begin
  vResponse := nil;
  try
    AClient.Get('hello', vResponse);
    WriteLn(ATitle, ': ', vResponse.StatusCode, ' ', vResponse.ResponseText);
  except
    on E: Exception do
      WriteLn(ATitle, ': refused (', E.Message, ')');
  end;
  vResponse.Free;
end;

var
  Demo: TDemo;
  Server: TRALServer;
  Plugin: TRALSelfSignedPlugin;
  Client: TRALClient;
begin
  Demo := TDemo.Create;
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Client := TRALClient.Create(nil);
  try
    Server.Port := 8443;
    Server.CreateRoute('hello', Demo.Hello);

    // 1. The plugin makes the certificate and turns https on when the server starts
    Plugin := TRALSelfSignedPlugin.Create(Server);
    Plugin.Folder := StringRAL(IncludeTrailingPathDelimiter({$IFDEF FPC}GetTempDir{$ELSE}TPath.GetTempPath{$ENDIF}) + 'ralselfsigned');
    Plugin.Server := Server;
    Server.Active := True;
    WriteLn('Certificate fingerprint: ', Plugin.Fingerprint);

    {$IFDEF FPC}
    Client.EngineType := 'fpHTTP';
    {$ELSE}
    Client.EngineType := 'Indy';
    {$ENDIF}
    Client.BaseURL.Text := 'https://localhost:8443';

    // 2. A client that pins another fingerprint refuses the server
    Client.SSL.Pins.Add('00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF');
    Call(Client, 'wrong pin');

    // 3. A client that pins the server's fingerprint accepts it, with no CA involved
    Client.SSL.Pins.Clear;
    Client.SSL.Pins.Add(string(Plugin.Fingerprint));
    Call(Client, 'right pin');
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
