program RALJWTAuthExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALJson, RALBase64, RALToken, RALAuthentication;

// JWT login: a route that gives a token for a user and password, and a route that
// only a Bearer token opens. The keys have a name (kid), so one can be replaced
// while the old tokens still work. Server and client meet in memory (the InProc
// engine); the basics of a server are in ConsoleApplication.

type
  TDemo = class
    procedure Login(ARequest: TRALRequest; AResponse: TRALResponse;
      AParams: TRALJWTParams; var AResult: boolean);
    procedure Me(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

// 2. OnGetToken decides who gets a token: the body is JSON with user and password;
// what goes into AParams is written inside the token
procedure TDemo.Login(ARequest: TRALRequest; AResponse: TRALResponse;
  AParams: TRALJWTParams; var AResult: boolean);
var
  Body: TRALJSONObject;
begin
  Body := TRALJSONObject(TRALJSON.ParseJSON(ARequest.RequestText));
  try
    AResult := (Body <> nil) and (Body.Get('password').AsString = 'secret');
    if AResult then
      AParams.Subject := Body.Get('user').AsString;
  finally
    Body.Free;
  end;
end;

procedure TDemo.Me(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello ' + ARequest.Identity.Name, rctTEXTPLAIN);
end;

function KeyOf(const AToken: StringRAL): string;
var
  Header: StringRAL;
begin
  Header := TRALBase64.Decode(TRALBase64.FromBase64Url(
    Copy(AToken, 1, Pos('.', string(AToken)) - 1)));
  Result := string(Header);
end;

procedure Call(AClient: TRALClient; const ATitle: string);
var
  Response: TRALResponse;
begin
  Response := nil;
  AClient.Get('me', Response);
  try
    Write(ATitle, ': ', Response.StatusCode);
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
  ServerJWT: TRALServerJWTAuth;
  ClientJWT, NewJWT: TRALClientJWTAuth;
  OldToken: StringRAL;
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Client := TRALClient.Create(nil);
  try
    Server.ServerName := 'jwt';
    Server.CreateRoute('me', Demo.Me);

    // 1. The server issues tokens on /gettoken: a key with a name (kid) signs them
    ServerJWT := TRALServerJWTAuth.Create(Server);
    ServerJWT.Keys.AddSecret('2026-10', 'a-long-secret-of-october');
    ServerJWT.OnGetToken := Demo.Login;
    ServerJWT.Server := Server;
    Server.Active := True;

    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://jwt';

    // 3. The client without a token is refused
    Call(Client, 'without a token');

    // 4. The client logs in by itself (Payload goes to /gettoken) and sends the token
    ClientJWT := TRALClientJWTAuth.Create(Client);
    ClientJWT.Payload.AddClaim('user', 'ana');
    ClientJWT.Payload.AddClaim('password', 'secret');
    Client.Authentication := ClientJWT;
    Call(Client, 'logged in');
    OldToken := ClientJWT.Token;
    WriteLn('  token header: ', KeyOf(OldToken));

    // 5. A new key is added: the newest one signs, the old one still checks
    ServerJWT.Keys.AddSecret('2026-11', 'a-long-secret-of-november');
    NewJWT := TRALClientJWTAuth.Create(Client);
    NewJWT.Payload.AddClaim('user', 'ana');
    NewJWT.Payload.AddClaim('password', 'secret');
    Client.Authentication := NewJWT;
    Call(Client, 'new login');
    WriteLn('  token header: ', KeyOf(NewJWT.Token));
    Client.Authentication := ClientJWT;
    Call(Client, 'old token');

    // 6. The old key is retired: its tokens stop counting
    ServerJWT.Keys.Find('2026-10').Retired := True;
    ClientJWT.AutoGetToken := False;
    Call(Client, 'old token, key retired');
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
