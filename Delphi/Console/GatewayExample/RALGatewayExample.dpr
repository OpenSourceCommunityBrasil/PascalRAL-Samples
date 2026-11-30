program RALGatewayExample;

// SCGI and uwsgi: two more ways for nginx to hand requests to this program,
// one connection per request. The same routes on both; only the engine and the
// port change. The basics of a server are in ConsoleApplication.
//
// nginx:
//   location /scgi/  { include scgi_params;  scgi_pass 127.0.0.1:4000;  scgi_buffering off; }
//   location /uwsgi/ { include uwsgi_params; uwsgi_pass 127.0.0.1:3031; uwsgi_buffering off; }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse,
  // 1. one unit per protocol (packages SCGIRAL and UwsgiRAL)
  RALSCGIServer, RALUwsgiServer;

type
  TApp = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Clock(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong from ' + ARequest.ClientInfo.IP, rctTEXTPLAIN);
end;

// a live stream: with scgi_buffering off nginx sends each event as it comes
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
  vScgi: TRALSCGIServer;
  vUwsgi: TRALUwsgiServer;
  vApp: TApp;
begin
  vScgi := TRALSCGIServer.Create(nil);
  vUwsgi := TRALUwsgiServer.Create(nil);
  vApp := TApp.Create;
  try
    // 2. each engine has its port; both listen on 127.0.0.1 and accept only
    //    loopback peers (a web server elsewhere goes in AllowedPeers)
    vScgi.Port := 4000;
    vUwsgi.Port := 3031;
    // 3. nginx passes the whole path: PathBase takes the prefix off, so
    //    /scgi/ping reaches the route 'ping'
    vScgi.PathBase := '/scgi';
    vUwsgi.PathBase := '/uwsgi';
    vScgi.CreateRoute('ping', vApp.Ping);
    vScgi.CreateRoute('relogio', vApp.Clock);
    vUwsgi.CreateRoute('ping', vApp.Ping);
    vUwsgi.CreateRoute('relogio', vApp.Clock);
    // 4. start
    vScgi.Active := True;
    vUwsgi.Active := True;
    WriteLn('SCGI on port ', vScgi.Port, ' (nginx: scgi_pass 127.0.0.1:4000)');
    WriteLn('uwsgi on port ', vUwsgi.Port, ' (nginx: uwsgi_pass 127.0.0.1:3031)');
    WriteLn('press ENTER to end application...');
    ReadLn;
    vScgi.Shutdown(10000);
    vUwsgi.Shutdown(10000);
  finally
    vApp.Free;
    vScgi.Free;
    vUwsgi.Free;
  end;
end.
