program ralBruteForceExample;

{ Blocks an address after N wrong passwords. The basics of a server are in
  ConsoleApplication; the Basic login is only what gives the plugin something
  to count. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALAuthentication, RALSecurity;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Validate(ARequest: TRALRequest; AResponse: TRALResponse;
      var AResult: boolean);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TDemo.Validate(ARequest: TRALRequest; AResponse: TRALResponse;
  var AResult: boolean);
begin
  AResult := (ARequest.Authorization.AsAuthBasic <> nil) and
    (ARequest.Authorization.AsAuthBasic.Password = 'secret');
end;

procedure Probe(AClient: TRALClient; const APassword: string);
var
  vResp: TRALResponse;
begin
  TRALClientBasicAuth(AClient.Authentication).Password := StringRAL(APassword);
  vResp := nil;
  AClient.Get('ping', vResp);
  try
    WriteLn('password "', APassword, '" -> ', vResp.StatusCode);
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vAuth: TRALServerBasicAuth;
  vBrute: TRALBruteForcePlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'brute';
    vServer.CreateRoute('ping', vDemo.Ping);
    vAuth := TRALServerBasicAuth.Create(vServer);
    vAuth.OnValidate := vDemo.Validate;
    vAuth.Server := vServer;
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://brute';
    vClient.Authentication := TRALClientBasicAuth.Create(vClient);
    TRALClientBasicAuth(vClient.Authentication).UserName := 'ana';

    // 1. The plugin counts the wrong passwords of an address and, at MaxTry,
    //    refuses (403) everything from it. The client sends a refused (401)
    //    request once more, so each wrong password counts twice: 4 is two.
    vBrute := TRALBruteForcePlugin.Create(vServer);
    vBrute.MaxTry := 4;
    vBrute.Server := vServer;
    vServer.Active := True;

    Probe(vClient, 'wrong1');
    Probe(vClient, 'wrong2');
    Probe(vClient, 'wrong3');
    // 2. Blocked: even the right password is refused now.
    Probe(vClient, 'secret');

    // 3. The server lifts the block (it also ends by itself after ExpirationTime).
    vBrute.Unblock('127.0.0.1');
    Probe(vClient, 'secret');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
