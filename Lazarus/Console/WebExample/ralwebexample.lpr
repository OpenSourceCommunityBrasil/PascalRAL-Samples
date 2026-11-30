program ralwebexample;

{ A small web site: TRALWebModule serves the files of the web folder and two
  routes decide which page answers (login.html asks, main.html welcomes).
  The basics of a server are in ConsoleApplication. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALServer, RALWebModule,
  Web.Routes in 'src/web.routes.pas';

var
  vServer: TRALServer;
  vWeb: TRALWebModule;
begin
  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  vWeb := TRALWebModule.Create(nil);
  try
    // 1. the web module, linked to the server
    vWeb.Server := vServer;

    // 2. where the site's files are: a relative folder is taken from the
    //    folder of the executable
    vWeb.DocumentRoot := 'web';

    // 3. the routes of the site (unit Web.Routes)
    RegisterWebRoutes(vWeb);

    vServer.Start;
    WriteLn('site running on port ', vServer.Port);
    WriteLn('open http://localhost:', vServer.Port, '/ in a browser');
    WriteLn('press ENTER to end application...');
    ReadLn;
    vServer.Stop;
  finally
    vWeb.Free;
    vServer.Free;
  end;
end.
