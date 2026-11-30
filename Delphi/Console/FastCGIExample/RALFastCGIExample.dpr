program RALFastCGIExample;

// FastCGI: a web server (nginx, Apache) receives the HTTP and hands the API
// requests to this program over one kept connection. The basics of a server
// are in ConsoleApplication.

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  // 1. the engine: the unit of the FastCGI server (package FastCGIRAL)
  RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALFastCGIServer;

type
  TApp = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Clock(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // ClientInfo.IP is the address of the real client, as the web server says
  AResponse.Answer(HTTP_OK, 'pong from ' + ARequest.ClientInfo.IP, rctTEXTPLAIN);
end;

// a live stream: with fastcgi_buffering off nginx sends each event as it comes
procedure TApp.Clock(ARequest: TRALRequest; AResponse: TRALResponse);
var
  vInt: Integer;
begin
  for vInt := 1 to 5 do
  begin
    AResponse.SendEvent(FormatDateTime('hh:nn:ss', Now));
    Sleep(1000);
  end;
end;

var
  vServer: TRALFastCGIServer;
  vApp: TApp;
begin
  vServer := TRALFastCGIServer.Create(nil);
  vApp := TApp.Create;
  try
    // 2. the port the web server connects to (fastcgi_pass 127.0.0.1:9000);
    //    the server listens on 127.0.0.1 and accepts only loopback peers
    vServer.Port := 9000;
    // 3. a web server on another machine: say where it connects from
    //    (then also set IPConfig.IPv4Bind to an address that machine reaches)
    // vServer.AllowedPeers.Add('10.0.0.5');
    vServer.CreateRoute('api/ping', vApp.Ping);
    vServer.CreateRoute('api/relogio', vApp.Clock);
    // 4. start: the web server's requests arrive as FastCGI records
    vServer.Active := True;
    WriteLn('FastCGI on port ', vServer.Port, '; nginx: fastcgi_pass 127.0.0.1:9000');
    WriteLn('press ENTER to end application...');
    ReadLn;
    vServer.Shutdown(10000);
  finally
    vApp.Free;
    vServer.Free;
  end;
end.
