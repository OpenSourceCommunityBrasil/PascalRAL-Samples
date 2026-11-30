program RALIdentityExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALAuthentication;

// Who is calling and what may they do: the authenticator fills ARequest.Identity
// (name and roles) and a route says which roles it needs. Server and client meet
// in memory (the InProc engine); the basics of a server are in ConsoleApplication.

type
  TDemo = class
    procedure Validate(ARequest: TRALRequest; AResponse: TRALResponse;
      var AResult: boolean);
    procedure GetRoles(ARequest: TRALRequest; const AUserName: StringRAL;
      AIdentity: TRALIdentity);
    procedure Profile(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Admin(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Validate(ARequest: TRALRequest; AResponse: TRALResponse;
  var AResult: boolean);
begin
  // any of the two users, with the same password (a demo: see PasswordListExample)
  AResult := ((ARequest.Authorization.AsAuthBasic.UserName = 'ana') or
    (ARequest.Authorization.AsAuthBasic.UserName = 'bia')) and
    (ARequest.Authorization.AsAuthBasic.Password = 'secret');
end;

// 1. After the login is accepted, the application says which roles the user has
procedure TDemo.GetRoles(ARequest: TRALRequest; const AUserName: StringRAL;
  AIdentity: TRALIdentity);
begin
  if AUserName = 'ana' then
    AIdentity.AddRoles('admin,sales')
  else
    AIdentity.AddRoles('sales');
end;

// 3. The handler reads who is calling from the request
procedure TDemo.Profile(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'user ' + ARequest.Identity.Name + ', admin: ' +
    BoolToStr(ARequest.Identity.HasRole('admin'), True), rctTEXTPLAIN);
end;

procedure TDemo.Admin(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'the admin area', rctTEXTPLAIN);
end;

procedure Call(AClient: TRALClient; const AUser, ARoute: string);
var
  Response: TRALResponse;
begin
  TRALClientBasicAuth(AClient.Authentication).UserName := StringRAL(AUser);
  Response := nil;
  AClient.Get(StringRAL(ARoute), Response);
  try
    Write(AUser, ' on /', ARoute, ': ', Response.StatusCode);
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
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Client := TRALClient.Create(nil);
  try
    Server.ServerName := 'identity';
    Server.CreateRoute('profile', Demo.Profile);
    // 2. A route can ask for a role: whoever does not have it gets 403
    Server.CreateRoute('admin', Demo.Admin).RequireRoles('admin');

    ServerAuth := TRALServerBasicAuth.Create(Server);
    ServerAuth.OnValidate := Demo.Validate;
    ServerAuth.OnGetRoles := Demo.GetRoles;
    ServerAuth.Server := Server;
    Server.Active := True;

    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://identity';
    ClientAuth := TRALClientBasicAuth.Create(Client);
    ClientAuth.Password := 'secret';
    Client.Authentication := ClientAuth;

    // 4. The same two calls, two users: the roles decide
    Call(Client, 'ana', 'profile');
    Call(Client, 'bia', 'profile');
    Call(Client, 'ana', 'admin');
    Call(Client, 'bia', 'admin');
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
