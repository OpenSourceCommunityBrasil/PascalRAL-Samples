program ralCSRFExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALCSRF;

// CSRF (cross-site request forgery): a malicious page makes the browser of a logged
// user send a POST to your site, and the browser attaches the cookies by itself.
// TRALCSRFPlugin refuses with 403 every request that changes state unless it brings
// the token it gave out, in a cookie and again in a header or form field (a page of
// another site cannot read the cookie to repeat it). The basics of a server are in
// ConsoleApplication; here it runs in memory (InProc) and the client is the probe,
// whose own cookie jar (Client.Cookies) keeps the ral_csrf cookie and sends it back.

type
  TApp = class
  public
    Csrf: TRALCSRFPlugin;
    procedure Form(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Pay(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Form(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 2. the page asks for a token: it goes in the body (a real page would put it in
  //    {{{csrf_field}}}) and in the ral_csrf cookie of this answer
  AResponse.Answer(HTTP_OK, Csrf.Token(ARequest, AResponse), rctTEXTPLAIN);
end;

procedure TApp.Pay(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'paid', rctTEXTPLAIN);
end;

procedure Post(AClient: TRALClient; const AWhat, AToken: string);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  if AToken <> '' then
    AClient.Request.AddHeader('X-CSRF-Token', StringRAL(AToken));
  vResp := nil;
  AClient.Post('pay', vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode);
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vApp: TApp;
  vResp: TRALResponse;
  vToken: string;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vApp := TApp.Create;
  vApp.Csrf := TRALCSRFPlugin.Create(nil);
  try
    vServer.ServerName := 'csrf';
    vServer.CreateRoute('form', vApp.Form).Allow([amGET]);
    vServer.CreateRoute('pay', vApp.Pay).Allow([amPOST]);

    // 1. the plugin guards every POST; the Secret signs the tokens (the same in all
    //    servers behind a balancer; empty uses a random one that dies with the process)
    vApp.Csrf.Server := vServer;
    vApp.Csrf.Secret := 'a long secret';
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://csrf';

    // 3. a POST with no token is refused
    Post(vClient, 'POST without token', '');

    vResp := nil;
    vClient.Get('form', vResp);
    try
      vToken := string(vResp.ResponseText);
    finally
      vResp.Free;
    end;

    // 4. the cookie of the answer is in the client's jar and goes by itself; the
    //    header repeats the token: accepted
    Post(vClient, 'POST with the token', vToken);
    // an attacker's page cannot read the cookie: the header is a guess
    Post(vClient, 'POST with a forged header', 'forged.token');
  finally
    vApp.Csrf.Free;
    vApp.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
