program ralBasicAuthExample;

{ Basic login with one fixed user and password, and a route that skips it. The basics
  of a server are in ConsoleApplication; here only the login and a probe. A list of
  users kept as password hashes is in PasswordListExample. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALParams, RALAuthentication;

type
  TDemo = class
    procedure Secret(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Open(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Secret(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'secret for ' + ARequest.Identity.Name, rctTEXTPLAIN);
end;

procedure TDemo.Open(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'open to anyone', rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const ARoute, AWhat: string);
var
  vResp: TRALResponse;
  vParam: TRALParam;
begin
  vResp := nil;
  AClient.Get(StringRAL(ARoute), vResp);
  try
    Write(AWhat, ' -> ', vResp.StatusCode);
    vParam := vResp.Params.GetKind['WWW-Authenticate', rpkHEADER];
    if vParam <> nil then
      Write('  WWW-Authenticate: ', string(vParam.AsString));
    WriteLn;
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vServerAuth: TRALServerBasicAuth;
  vClientAuth: TRALClientBasicAuth;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'basic';
    vServer.CreateRoute('secret', vDemo.Secret);
    // 3. A route that skips the login (here for GET)
    vServer.CreateRoute('open', vDemo.Open).SkipAuth([amGET]);

    // 1. The server checks one fixed user and password
    vServerAuth := TRALServerBasicAuth.Create(vServer);
    vServerAuth.UserName := 'ana';
    vServerAuth.Password := 'right';
    vServerAuth.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://basic';

    // no password yet: the client has no authenticator
    Probe(vClient, 'secret', 'no password');
    Probe(vClient, 'open', 'SkipAuth route, no password');

    // 2. The client sends the Authorization: Basic header of its UserName and Password
    vClientAuth := TRALClientBasicAuth.Create(vClient);
    vClient.Authentication := vClientAuth;
    vClientAuth.UserName := 'ana';
    vClientAuth.Password := 'right';
    Probe(vClient, 'secret', 'right password');
    vClientAuth.Password := 'wrong';
    Probe(vClient, 'secret', 'wrong password');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
