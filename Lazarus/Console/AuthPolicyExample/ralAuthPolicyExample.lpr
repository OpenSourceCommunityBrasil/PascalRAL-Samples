program ralAuthPolicyExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALAuthentication, RALAuthorization;

// An authorization policy is a named rule: roles and claims the caller must have,
// and a route points to it by name. Server and client meet in memory (the InProc
// engine); the basics of a server are in ConsoleApplication, and the roles of a
// route alone are in IdentityExample.

type
  TDemo = class
    procedure Validate(ARequest: TRALRequest; AResponse: TRALResponse;
      var AResult: boolean);
    procedure GetRoles(ARequest: TRALRequest; const AUserName: StringRAL;
      AIdentity: TRALIdentity);
    procedure Report(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Validate(ARequest: TRALRequest; AResponse: TRALResponse;
  var AResult: boolean);
begin
  AResult := ARequest.Authorization.AsAuthBasic.Password = 'secret';
end;

// the identity of each user: roles, and the department as a claim
procedure TDemo.GetRoles(ARequest: TRALRequest; const AUserName: StringRAL;
  AIdentity: TRALIdentity);
begin
  if AUserName = 'ana' then
  begin
    AIdentity.AddRoles('admin');
    AIdentity.SetClaim('dept', 'it');
  end
  else if AUserName = 'bia' then
  begin
    AIdentity.AddRoles('sales');
    AIdentity.SetClaim('dept', 'sales');
  end
  else if AUserName = 'caio' then
  begin
    AIdentity.AddRoles('sales');
    AIdentity.SetClaim('dept', 'hr');
  end
  else
    AIdentity.AddRoles('viewer');
end;

procedure TDemo.Report(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'sales report for ' + ARequest.Identity.Name, rctTEXTPLAIN);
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
  Policies: TRALAuthorizationPlugin;
  Rule: TRALAuthPolicy;
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Client := TRALClient.Create(nil);
  try
    Server.ServerName := 'policy';

    ServerAuth := TRALServerBasicAuth.Create(Server);
    ServerAuth.OnValidate := Demo.Validate;
    ServerAuth.OnGetRoles := Demo.GetRoles;
    ServerAuth.Server := Server;

    // 1. The plugin holds the policies; "sales" asks for the role sales or admin...
    Policies := TRALAuthorizationPlugin.Create(Server);
    Rule := Policies.Policies.AddPolicy('sales', 'sales,admin');
    // 2. ...and, besides the role, a claim of the identity: department sales or it
    Rule.Claims.Add('dept=sales|it');
    Policies.Server := Server;

    // 3. A route points to a policy by its name
    Server.CreateRoute('report', Demo.Report).Policy := 'sales';
    // a name no policy has is refused: a typo never opens a route
    Server.CreateRoute('typo', Demo.Report).Policy := 'sale';
    Server.Active := True;

    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://policy';
    ClientAuth := TRALClientBasicAuth.Create(Client);
    ClientAuth.Password := 'secret';
    Client.Authentication := ClientAuth;

    // 4. Each user meets the rule: ana and bia pass; caio has the role but not
    // the department; dan has neither
    Call(Client, 'ana', 'report');
    Call(Client, 'bia', 'report');
    Call(Client, 'caio', 'report');
    Call(Client, 'dan', 'report');
    Call(Client, 'ana', 'typo');
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
