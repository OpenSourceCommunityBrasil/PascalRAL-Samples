program ralDigestAuthExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALDigest;

// HTTP Digest authentication (RFC 7616): the password never travels, only a hash
// of it. Server and client meet in memory (the InProc engine), so there is no
// port; the basics of a server are in ConsoleApplication.

type
  TDemo = class
    procedure Secret(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Secret(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'the vault is open', rctTEXTPLAIN);
end;

procedure Call(AClient: TRALClient; const ATitle: string);
var
  vResponse: TRALResponse;
begin
  vResponse := nil;
  AClient.Get('secret', vResponse);
  try
    Write(ATitle, ': ', vResponse.StatusCode);
    if vResponse.StatusCode = HTTP_OK then
      Write(' ', vResponse.ResponseText);
    WriteLn;
  finally
    vResponse.Free;
  end;
end;

var
  Demo: TDemo;
  Server: TRALInProcServer;
  Client: TRALClient;
  ServerDigest: TRALServerDigest;
  ClientDigest: TRALClientDigest;
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Client := TRALClient.Create(nil);
  try
    Server.ServerName := 'vault';
    Server.CreateRoute('secret', Demo.Secret);

    // 1. The server asks for Digest: one user, one password
    ServerDigest := TRALServerDigest.Create(Server);
    ServerDigest.UserName := 'admin';
    ServerDigest.Password := 'secret';
    ServerDigest.Server := Server;
    Server.Active := True;

    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://vault';

    // 2. A client with no authentication is refused with a challenge
    Call(Client, 'without a password');

    // 3. The client answers the challenge with a hash, not with the password
    ClientDigest := TRALClientDigest.Create(Client);
    ClientDigest.UserName := 'admin';
    ClientDigest.Password := 'secret';
    Client.Authentication := ClientDigest;
    Call(Client, 'with the password');

    // 4. A wrong password is refused too
    ClientDigest.Password := 'wrong';
    Call(Client, 'with a wrong password');
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
