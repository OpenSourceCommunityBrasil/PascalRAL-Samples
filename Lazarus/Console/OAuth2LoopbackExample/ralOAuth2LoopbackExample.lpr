program ralOAuth2LoopbackExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  {$IFDEF MSWINDOWS}Windows, {$IFDEF FPC}ShellApi{$ELSE}Winapi.ShellAPI{$ENDIF},{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALClient, RALResponse, RALServer,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer{$ELSE}RALIndyClient, RALIndyServer{$ENDIF},
  RALOAuth2;

// Login of a desktop program through the browser (RFC 8252): the program opens
// the authorization page, the browser comes back to http://127.0.0.1:8765/callback
// with a code and the program trades it for a token. No password reaches it.
// Run OAuth2ServerExample first; the server comes from RAL_OAUTH2_HOST and
// RAL_OAUTH2_PORT (default 127.0.0.1:8080). With RAL_NO_BROWSER=1 the page is
// only printed: open it yourself, or fetch it with curl -L.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

procedure OpenBrowser(const AURL: string);
begin
  if Env('RAL_NO_BROWSER', '') <> '' then
    Exit;
  try
    {$IFDEF MSWINDOWS}
    ShellExecute(0, 'open', PChar(AURL), nil, nil, SW_SHOWNORMAL);
    {$ELSE}
    {$IFDEF UNIX}
    ExecuteProcess('/usr/bin/xdg-open', [AURL]);
    {$ENDIF}
    {$ENDIF}
  except
    // no browser here: the printed address is enough
  end;
end;

var
  Client: TRALClient;
  OAuth2: TRALClientOAuth2;
  Receiver: TRALServer;
  Loopback: TRALOAuth2Loopback;
  Response: TRALResponse;
  Base, Url, State, Code, ReturnedState, Error: StringRAL;
begin
  Client := TRALClient.Create(nil);
  OAuth2 := TRALClientOAuth2.Create(Client);
  {$IFDEF FPC}
  Receiver := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Receiver := TRALIndyServer.Create(nil);
  {$ENDIF}
  Loopback := TRALOAuth2Loopback.Create(nil);
  try
    {$IFDEF FPC}
    Client.EngineType := 'fpHTTP';
    {$ELSE}
    Client.EngineType := 'Indy';
    {$ENDIF}
    Base := 'http://' + Env('RAL_OAUTH2_HOST', '127.0.0.1') + ':' +
      Env('RAL_OAUTH2_PORT', '8080');
    Client.BaseURL.Text := Base;

    // 1. The program is a public client: it has an id and no secret
    OAuth2.TokenURL := '/oauth/token';
    OAuth2.ClientID := 'desktop';
    OAuth2.Scope := 'orders';
    OAuth2.GrantType := ogtAuthorizationCode;
    Client.Authentication := OAuth2;

    // 2. A small server on 127.0.0.1 receives the browser's return
    Receiver.Port := 8765;
    Loopback.Server := Receiver;
    Loopback.Path := '/callback';

    // 3. The page the user logs in on (with PKCE and a state) goes to the browser
    Url := OAuth2.AuthorizationURL(Base + '/oauth/authorize', Loopback.RedirectURI, State);
    WriteLn('Open this address to log in:');
    WriteLn(Url);
    Flush(Output); // a pipe or a file would only see it at the end
    OpenBrowser(string(Url));

    // 4. Wait for the browser to come back with the code
    if not Loopback.WaitForCode(60000, Code, ReturnedState, Error) then
    begin
      WriteLn('No code came back ', Error);
      Exit;
    end;
    WriteLn('The browser returned a code');

    // 5. The code is traded for a token by the next call
    OAuth2.SetAuthorizationCode(Code, ReturnedState);
    Response := nil;
    Client.Get('orders', Response);
    try
      WriteLn('GET /orders: ', Response.StatusCode, ' ', Response.ResponseText);
    finally
      Response.Free;
    end;
  finally
    Loopback.Free;
    Receiver.Free;
    OAuth2.Free;
    Client.Free;
  end;
end.
