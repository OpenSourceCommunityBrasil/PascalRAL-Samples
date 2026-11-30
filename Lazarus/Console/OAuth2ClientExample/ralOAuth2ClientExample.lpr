program ralOAuth2ClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALClient, RALResponse,
  {$IFDEF FPC}RALfpHTTPClient{$ELSE}RALIndyClient{$ENDIF},
  RALOAuth2;

// An OAuth2 client (client_credentials): it asks the authorization server for a
// token, sends it on every call and asks for another before it expires. Run
// OAuth2ServerExample first; the server comes from RAL_OAUTH2_HOST and
// RAL_OAUTH2_PORT (default 127.0.0.1:8080).

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

procedure Call(AClient: TRALClient; AOAuth2: TRALClientOAuth2; const ATitle: string);
var
  vResponse: TRALResponse;
begin
  vResponse := nil;
  AClient.Get('orders', vResponse);
  try
    Write(ATitle, ': ', vResponse.StatusCode);
    if vResponse.StatusCode = 200 then
      Write(' ', vResponse.ResponseText, ', token ...',
        Copy(string(AOAuth2.AccessToken), Length(AOAuth2.AccessToken) - 7, 8));
    WriteLn;
  finally
    vResponse.Free;
  end;
end;

var
  Client: TRALClient;
  OAuth2: TRALClientOAuth2;
begin
  Client := TRALClient.Create(nil);
  OAuth2 := TRALClientOAuth2.Create(Client);
  try
    {$IFDEF FPC}
    Client.EngineType := 'fpHTTP';
    {$ELSE}
    Client.EngineType := 'Indy';
    {$ENDIF}
    Client.BaseURL.Text := 'http://' + Env('RAL_OAUTH2_HOST', '127.0.0.1') + ':' +
      Env('RAL_OAUTH2_PORT', '8080');

    // 1. With no authentication the route is closed
    Call(Client, OAuth2, 'without a token');

    // 2. The client knows where the token comes from and who it is
    OAuth2.TokenURL := '/oauth/token';
    OAuth2.ClientID := 'erp';
    OAuth2.ClientSecret := 'erp-secret';
    OAuth2.Scope := 'orders';
    OAuth2.RefreshMargin := 1;
    Client.Authentication := OAuth2;

    // 3. The first call gets the token; the next ones reuse it
    Call(Client, OAuth2, 'first call');
    Call(Client, OAuth2, 'second call');

    // 4. The token lives 5 seconds on the server: the client renews it alone
    WriteLn('waiting for the token to expire...');
    Sleep(6000);
    Call(Client, OAuth2, 'after the expiry');
  finally
    OAuth2.Free;
    Client.Free;
  end;
end.
