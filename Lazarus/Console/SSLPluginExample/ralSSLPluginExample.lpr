program ralSSLPluginExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils{$IFNDEF FPC}, System.IOUtils{$ENDIF},
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient{$ELSE}RALIndyServer, RALIndyClient{$ENDIF},
  RALSelfSigned, RALSSLPlugin;

// One TLS plugin for every engine: TRALSSLPlugin holds the certificate and the key
// and the server serves https with them, whatever engine it is. The plugin is
// sovereign: while it is linked, the engine's own SSL properties are ignored.
// Here the certificate comes from RALSelfSigned used as a generator (no server
// linked); in production CertFile and KeyFile point to your own PEM files.
// The OpenSSL libraries must be reachable (the basics of a server are in
// ConsoleApplication).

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
  Generator: TRALSelfSignedPlugin;
  TLS: TRALSSLPlugin;
  Client: TRALClient;
begin
  Demo := TDemo.Create;
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Client := TRALClient.Create(nil);
  Generator := TRALSelfSignedPlugin.Create(nil);
  TLS := TRALSSLPlugin.Create(Server);
  try
    Server.Port := 8443;
    Server.CreateRoute('hello', Demo.Hello);

    // 1. Make a certificate to play with (skip this: use your own PEM files)
    Generator.Folder := StringRAL(IncludeTrailingPathDelimiter({$IFDEF FPC}GetTempDir{$ELSE}TPath.GetTempPath{$ENDIF}) + 'ralsslplugin');
    Generator.LoadOrGenerate;

    // 2. Link the TLS plugin to the server: the files are all it needs
    TLS.CertFile := StringRAL(Generator.CertificateFile);
    TLS.KeyFile := StringRAL(Generator.PrivateKeyFile);
    TLS.Server := Server;
    Server.Active := True;

    {$IFDEF FPC}
    Client.EngineType := 'fpHTTP';
    {$ELSE}
    Client.EngineType := 'Indy';
    {$ENDIF}
    Client.BaseURL.Text := 'https://localhost:8443';

    // 3. The client trusts the fingerprint it was told, no CA involved
    Client.SSL.Pins.Add(string(Generator.Fingerprint));
    Call(Client, 'https');

    // 4. Plugin off: the same server answers plain http only
    Server.Active := False;
    TLS.Enabled := False;
    Server.Active := True;
    Client.SSL.Pins.Clear;
    Client.BaseURL.Text := 'http://localhost:8443';
    Call(Client, 'http');
  finally
    Client.Free;
    Server.Free;
    Generator.Free;
    Demo.Free;
  end;
end.
