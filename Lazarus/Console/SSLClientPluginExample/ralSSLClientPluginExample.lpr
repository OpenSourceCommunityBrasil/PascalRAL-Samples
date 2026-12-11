program ralSSLClientPluginExample;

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

// TLS on the CLIENT side, for any engine: TRALSSLClientPlugin holds the
// certificate authorities the client trusts (CAFile), and optionally a client
// certificate. While it is linked to the client, the engine's own SSL
// properties are ignored. Here the server's own certificate is the authority
// (it is self-signed); with a real server, CAFile is the file of the authority
// that signed its certificate. The OpenSSL libraries must be reachable. The
// server side of TLS is in SSLPluginExample.

type
  TDemo = class
    procedure Hello(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Hello(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello over https', rctTEXTPLAIN);
end;

var
  ClientPlugin: TRALSSLClientPlugin;

function NewClient(const ACAFile: string): TRALClient;
begin
  Result := TRALClient.Create(nil);
  {$IFDEF FPC}
  Result.EngineType := 'fpHTTP';
  {$ELSE}
  Result.EngineType := 'Indy';
  {$ENDIF}
  Result.ShareConnection := False;
  Result.BaseURL.Text := 'https://localhost:8443';
  ClientPlugin := TRALSSLClientPlugin.Create(nil);
  ClientPlugin.UseSystemCAs := False;
  ClientPlugin.CAFile := StringRAL(ACAFile);
  ClientPlugin.Client := Result;
end;

// the plugin goes before the client it is linked to
procedure FreeClient(var AClient: TRALClient);
begin
  FreeAndNil(ClientPlugin);
  FreeAndNil(AClient);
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
      WriteLn(ATitle, ': refused');
  end;
  vResponse.Free;
end;

var
  Demo: TDemo;
  Server: TRALServer;
  Generator, Other: TRALSelfSignedPlugin;
  TLS: TRALSSLPlugin;
  Client: TRALClient;
  Folder: string;
begin
  Demo := TDemo.Create;
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Generator := TRALSelfSignedPlugin.Create(nil);
  Other := TRALSelfSignedPlugin.Create(nil);
  TLS := TRALSSLPlugin.Create(Server);
  Client := nil;
  try
    Folder := IncludeTrailingPathDelimiter({$IFDEF FPC}GetTempDir{$ELSE}TPath.GetTempPath{$ENDIF}) + 'ralsslclient';

    // 1. A server with a self-signed certificate, and a stranger's certificate
    Generator.Folder := StringRAL(Folder);
    Generator.FileName := 'server';
    Generator.LoadOrGenerate;
    Other.Folder := StringRAL(Folder);
    Other.FileName := 'stranger';
    Other.CommonName := 'stranger';
    Other.LoadOrGenerate;
    Server.Port := 8443;
    Server.CreateRoute('hello', Demo.Hello);
    TLS.CertFile := StringRAL(Generator.CertificateFile);
    TLS.KeyFile := StringRAL(Generator.PrivateKeyFile);
    TLS.Server := Server;
    Server.Active := True;

    // 2. The client trusts the authority that signed the server: it answers
    Client := NewClient(string(Generator.CertificateFile));
    Call(Client, 'trusted authority');
    FreeClient(Client);

    // 3. The client trusts only a stranger: the certificate is refused
    Client := NewClient(string(Other.CertificateFile));
    Call(Client, 'other authority');
  finally
    FreeClient(Client);
    Server.Free;
    Generator.Free;
    Other.Free;
    Demo.Free;
  end;
end.
