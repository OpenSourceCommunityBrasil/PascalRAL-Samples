unit Web.Routes;

{ The routes of the site: what happens when a page is asked for. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

interface

uses
  Classes, SysUtils,
  RALTypes, RALWebModule, RALServer, RALRequest, RALResponse;

procedure RegisterWebRoutes(AModule: TRALWebModule);

implementation

var
  gRoot: string;

procedure IndexReply(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(gRoot + 'index.html');
end;

procedure LoginReply(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // the form of index.html posts username and password to /login
  if (ARequest.ParamByName('username').AsString = 'admin') and
     (ARequest.ParamByName('password').AsString = 'admin') then
    AResponse.Answer(gRoot + 'main.html')
  else
    AResponse.Answer(gRoot + 'index.html');
end;

procedure RegisterWebRoutes(AModule: TRALWebModule);
begin
  gRoot := IncludeTrailingPathDelimiter(string(AModule.DocumentRoot));
  // 4. the module serves the files of DocumentRoot; a route answers a page by itself
  AModule.CreateRoute('/', IndexReply).AllowedMethods := [amGET, amPOST];
  AModule.CreateRoute('login', LoginReply).AllowedMethods := [amGET, amPOST];
end;

end.
