program RALPasswordListExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALAuthentication, RALPassword;

// The users of a Basic login kept as password hashes, never as passwords. The
// algorithms themselves are in PasswordHashExample. Server and client meet in
// memory (the InProc engine); the basics of a server are in ConsoleApplication.

type
  TDemo = class
    procedure Secret(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Secret(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello ' + ARequest.Identity.Name, rctTEXTPLAIN);
end;

procedure Call(AClient: TRALClient; const AUser, APassword: string);
var
  Response: TRALResponse;
begin
  TRALClientBasicAuth(AClient.Authentication).UserName := StringRAL(AUser);
  TRALClientBasicAuth(AClient.Authentication).Password := StringRAL(APassword);
  Response := nil;
  AClient.Get('secret', Response);
  try
    Write(AUser, ' / ', APassword, ': ', Response.StatusCode);
    if Response.StatusCode = HTTP_OK then
      Write(' ', Response.ResponseText);
    WriteLn;
  finally
    Response.Free;
  end;
end;

var
  Demo: TDemo;
  Server: TRALInProcServer;
  Client: TRALClient;
  ServerAuth: TRALServerBasicAuth;
  ClientAuth: TRALClientBasicAuth;
  Users: TRALPasswordList;
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Client := TRALClient.Create(nil);
  Users := TRALPasswordList.Create(nil);
  try
    // 1. The list keeps one hash per user (Argon2id by default); the password is gone
    Users.SetPassword('ana', 'ana-password');
    Users.SetPassword('bia', 'bia-password');
    WriteLn('stored for ana: ', Copy(string(Users.HashOf('ana')), 1, 40), '...');
    // the same lines can live in a file (Users.FileName, the htpasswd layout)

    Server.ServerName := 'users';
    Server.CreateRoute('secret', Demo.Secret);

    // 2. The Basic login checks the password against the list
    ServerAuth := TRALServerBasicAuth.Create(Server);
    ServerAuth.Passwords := Users;
    ServerAuth.Server := Server;
    Server.Active := True;

    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://users';
    ClientAuth := TRALClientBasicAuth.Create(Client);
    Client.Authentication := ClientAuth;

    // 3. Right password, wrong password, a user that does not exist: an unknown
    // user takes as long as a wrong password, so the time does not tell who exists
    Call(Client, 'ana', 'ana-password');
    Call(Client, 'ana', 'bia-password');
    Call(Client, 'zed', 'whatever');
  finally
    Client.Free;
    Server.Free;
    Users.Free;
    Demo.Free;
  end;
end.
