program RALServiceExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALServiceHost, RALSystemLog;

// A server that runs as a Windows service, a systemd daemon or in a console, from the
// same executable (package RALHostingPackage):
//   RALServiceExample install     installs the service (Windows, as administrator) or
//                                 writes the systemd unit (Linux: UnitDir)
//   RALServiceExample console     runs here until Ctrl+C
//   RALServiceExample uninstall   removes it
// The basics of a server are in ConsoleApplication.

type
  TDemo = class
  public
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Slow(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TDemo.Slow(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // two seconds, to watch a stop wait for it
  Sleep(2000);
  AResponse.Answer(HTTP_OK, 'slow one finished', rctTEXTPLAIN);
end;

var
  FDemo: TDemo;
  FServer: TRALServer;
  FHost: TRALServiceHost;
  FLog: TRALSystemLog;
begin
  FDemo := TDemo.Create;
  FServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  FHost := TRALServiceHost.Create(nil);
  FLog := TRALSystemLog.Create(nil);
  try
    FServer.Port := 8000;
    FServer.CreateRoute('ping', FDemo.Ping);
    FServer.CreateRoute('slow', FDemo.Slow);

    // 1. the system log: Event Log on Windows, syslog (the journal under systemd) on Linux
    FLog.Ident := 'ralservice';

    // 2. the host: the name the system knows the service by, and the server it runs
    FHost.ServiceName := 'RALService';
    FHost.DisplayName := 'RAL - service example';
    FHost.Description := 'PascalRAL 2.0: a server as a service';
    FHost.Server := FServer;
    // 3. the host's messages go to the system log
    FHost.OnLog := FLog.WriteText;
    // arguments the installed service starts with (here, "run")
    FHost.StartArgs := 'run';

    // 4. Run reads the first parameter (install, uninstall, start, stop, console) and
    //    does it; with none it runs as the service. A stop calls Shutdown: the /slow
    //    in progress finishes with 200 and whoever arrives next gets 503
    FHost.Run;
  finally
    FLog.Free;
    FHost.Free;
    FServer.Free;
    FDemo.Free;
  end;
end.
