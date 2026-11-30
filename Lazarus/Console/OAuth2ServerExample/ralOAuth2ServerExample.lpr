program ralOAuth2ServerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse,
  {$IFDEF FPC}RALfpHTTPServer{$ELSE}RALIndyServer{$ENDIF},
  RALOAuth2;

// An OAuth2 authorization server: it issues access tokens, and the same server
// protects a route with them (the basics of a server are in ConsoleApplication).
// Two clients are known: "erp", a system with a secret (client_credentials), and
// "desktop", a program with no secret that sends the user through the browser
// (authorization_code with PKCE). Run OAuth2ClientExample or
// OAuth2LoopbackExample next. Options: --port=8080

type
  TAuthority = class
    procedure Authorize(ARequest: TRALRequest; AResponse: TRALResponse;
      const AClientID, AScope: StringRAL; var ASubject: StringRAL;
      var AConsent: TRALOAuth2Consent);
    procedure Orders(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure ValidateClient(ARequest: TRALRequest; const AClientID,
      AClientSecret: StringRAL; var AValid: boolean);
  end;

procedure TAuthority.Authorize(ARequest: TRALRequest; AResponse: TRALResponse;
  const AClientID, AScope: StringRAL; var ASubject: StringRAL;
  var AConsent: TRALOAuth2Consent);
begin
  // a real server writes a login page here and answers ocPending; the demo
  // lets "ana" in at once
  ASubject := 'ana';
  AConsent := ocApproved;
end;

procedure TAuthority.Orders(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'orders of ' + ARequest.Identity.Name, rctTEXTPLAIN);
end;

procedure TAuthority.ValidateClient(ARequest: TRALRequest; const AClientID,
  AClientSecret: StringRAL; var AValid: boolean);
begin
  AValid := ((AClientID = 'erp') and (AClientSecret = 'erp-secret')) or
    ((AClientID = 'desktop') and (AClientSecret = ''));
end;

function PortOption: Integer;
var
  vInt: Integer;
begin
  Result := 8080;
  for vInt := 1 to ParamCount do
    if Copy(ParamStr(vInt), 1, 7) = '--port=' then
      Result := StrToIntDef(Copy(ParamStr(vInt), 8, 10), Result);
end;

var
  Authority: TAuthority;
  Server: TRALServer;
  OAuth2: TRALServerOAuth2;
begin
  Authority := TAuthority.Create;
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  try
    Server.Port := PortOption;
    Server.CreateRoute('orders', Authority.Orders, 'needs a token');

    // 1. The authorization server: it signs tokens and knows its clients
    OAuth2 := TRALServerOAuth2.Create(Server);
    OAuth2.SignSecretKey := 'a-long-secret-kept-out-of-the-source';
    OAuth2.AccessTokenLifetime := 5; // seconds, short so the client renews in the demo
    OAuth2.OnValidateClient := Authority.ValidateClient;
    // 2. The browser flow: where the code may be sent, and who logs in
    OAuth2.RedirectURIs.Add('desktop=http://127.0.0.1:8765/callback');
    OAuth2.OnAuthorize := Authority.Authorize;
    // 3. The same plugin checks the token of a request to /orders
    OAuth2.Server := Server;

    Server.Active := True;
    WriteLn('OAuth2 server on port ', Server.Port, ': POST /oauth/token, GET /oauth/authorize, GET /orders');
    WriteLn('Press Enter to stop');
    Flush(Output);
    ReadLn;
  finally
    Server.Free;
    Authority.Free;
  end;
end.
