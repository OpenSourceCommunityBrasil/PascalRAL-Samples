program RALDpmExample;

{ A server whose RAL comes from the Delphi Package Manager (DPM): no library
  path, no RAL package installed in the IDE. The references are in
  RALDpmExample.dproj (see the README). The basics of a server are in
  ConsoleApplication. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  // 1. these units are found through $(DPMSearch), the search path that
  //    "dpm install" wrote into the .dproj: the compiled RAL in the DPM cache
  RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse,
  // 2. the engine is the id that was installed (.Engine.Indy); it brought the
  //    core id with it, and the Indy that comes with Delphi
  RALIndyServer;

type
  TApp = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

var
  vApp: TApp;
  vServer: TRALServer;
begin
  vApp := TApp.Create;
  vServer := TRALIndyServer.Create(nil);
  try
    vServer.CreateRoute('ping', vApp.Ping);
    vServer.Start;
    // 3. RALVERSION is the version of the DPM package the project points to
    Writeln('PascalRAL ', RALVERSION, ' from the DPM: ', vServer.ClassName,
      ' on port ', vServer.Port);
    Writeln('try http://localhost:', vServer.Port, '/ping');
    Writeln('press ENTER to end application...');
    Readln;
    vServer.Stop;
  finally
    vServer.Free;
    vApp.Free;
  end;
end.
