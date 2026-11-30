program ralWebSessionExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALParams, RALKeyValueStore, RALInProc, RALWebModule;

// A web session keeps data per visitor: the browser holds only a cookie, the server
// (or the cookie itself) holds the values. The basics of a server are in
// ConsoleApplication; here it runs in memory (InProc) and the client is the probe,
// which sends back the session cookie by hand, as a browser would.
// Run it with --cookie to keep the session in the browser instead of a store.

type
  TApp = class
  public
    Web: TRALWebModule;
    procedure Login(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Me(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Logout(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Login(ARequest: TRALRequest; AResponse: TRALResponse);
var
  vSession: TRALWebSession;
begin
  // 4. at the login a new id keeps the values (against session fixation)
  vSession := Web.RegenerateSession(ARequest, AResponse);
  vSession.Values['user'] := ARequest.ParamByName('user').AsString;
  AResponse.Answer(HTTP_OK, 'logged in', rctTEXTPLAIN);
end;

procedure TApp.Me(ARequest: TRALRequest; AResponse: TRALResponse);
var
  vSession: TRALWebSession;
begin
  // 3. OpenSession finds the session of the cookie or creates one
  vSession := Web.OpenSession(ARequest, AResponse);
  if vSession.HasValue('user') then
    AResponse.Answer(HTTP_OK, 'hello, ' + vSession.Values['user'], rctTEXTPLAIN)
  else
    AResponse.Answer(HTTP_OK, 'nobody is logged in', rctTEXTPLAIN);
end;

procedure TApp.Logout(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 5. EndSession wipes it and tells the browser to drop the cookie
  Web.EndSession(ARequest, AResponse);
  AResponse.Answer(HTTP_OK, 'logged out', rctTEXTPLAIN);
end;

var
  gCookie: StringRAL;

procedure Ask(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
  vCookie: TRALCookie;
begin
  AClient.Request.Clear;
  if gCookie <> '' then
    AClient.Request.AddCookie('ral_websession', gCookie);
  vResp := nil;
  AClient.Get(StringRAL(APath), vResp);
  try
    WriteLn('GET /', APath, ' -> ', string(vResp.ResponseText));
    // the session cookie the answer sets, to send back next time
    vCookie := GetRALCookieFromParam('ral_websession', vResp.Params);
    if vCookie.Name <> '' then
      gCookie := vCookie.Value;
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vStore: TRALFileStore;
  vApp: TApp;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vStore := TRALFileStore.Create(nil);
  vApp := TApp.Create;
  vApp.Web := TRALWebModule.Create(nil);
  try
    vServer.ServerName := 'websession';
    vApp.Web.Server := vServer;

    // 1. where the session lives: wssMemory (the default), wssStore (a store shared
    //    by servers) or wssCookie (in the browser, ciphered and signed)
    if ParamStr(1) = '--cookie' then
    begin
      vApp.Web.SessionStorage := wssCookie;
      vApp.Web.SessionSecret := 'a long secret shared by every server';
    end
    else
    begin
      vStore.Folder := 'websessions';
      vApp.Web.SessionStore := vStore;
      vApp.Web.SessionStorage := wssStore;
    end;

    // 2. routes use the session through the module
    vServer.CreateRoute('login/:user', vApp.Login);
    vServer.CreateRoute('me', vApp.Me);
    vServer.CreateRoute('logout', vApp.Logout);
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://websession';

    Ask(vClient, 'me');
    Ask(vClient, 'login/ana');
    Ask(vClient, 'me');
    Ask(vClient, 'logout');
    gCookie := '';   // the answer told the browser to drop the cookie
    Ask(vClient, 'me');
    vStore.Clear;
  finally
    vApp.Web.Free;
    vApp.Free;
    vStore.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
