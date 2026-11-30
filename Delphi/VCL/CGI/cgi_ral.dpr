program cgi_ral;

// CGI: the web server (IIS, Apache) starts this program once per request and
// talks to it through environment variables and stdin/stdout, so the program
// must write nothing else to the console. The basics of a server are in the
// ConsoleApplication example.

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  RALConsts, RALMIMETypes, RALRequest, RALResponse,
  // 1. the engine: the CGI server
  RALCGIServer;

type
  TMyApp = class
  private
    FServer: TRALCGIServer;
    procedure Test(ARequest: TRALRequest; AResponse: TRALResponse);
  public
    constructor Create;
    destructor Destroy; override;
  end;

constructor TMyApp.Create;
begin
  FServer := TRALCGIServer.Create(nil);
  // 2. a route links a path to a handler, as in any server
  FServer.CreateRoute('teste', Test);
  // 3. Start answers the request this process was started for and returns;
  //    there is no port to listen on
  FServer.Start;
end;

destructor TMyApp.Destroy;
begin
  FServer.Free;
  inherited Destroy;
end;

procedure TMyApp.Test(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'RAL CGI Tester Delphi', rctTEXTPLAIN);
end;

var
  vApp: TMyApp;
begin
  vApp := TMyApp.Create;
  vApp.Free;
end.
