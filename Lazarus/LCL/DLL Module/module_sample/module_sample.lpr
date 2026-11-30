library module_sample;

// A module in a library (DLL). The host program (server_bridge) loads this file
// and hands it its server; the module adds its routes to that server. The host
// and the module are built apart, so only a contract crosses between them: the
// three exported functions below. The basics of a server are in ConsoleApplication.
//
// Build the host and the library with the runtime package PascalRAL, so both
// share one copy of the RAL classes (and, on Delphi, one memory manager).

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  // the host and the library must share one memory manager: on Delphi the
  // runtime packages do it; on FPC cmem, first in the uses of both
  {$IFDEF FPC}cmem,{$ENDIF}
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse;

type
  // 1. the module: a group of routes that lives apart from the server
  TModuleTest = class(TRALModuleRoutes)
  protected
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  gModule: TModuleTest;

constructor TModuleTest.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateRoute('ping', Ping);
end;

procedure TModuleTest.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong from the DLL', rctTEXTPLAIN);
end;

// 2. the contract: the host calls these three by name. The server crosses as
//    an object; the description crosses as a PAnsiChar, so no string (and no
//    memory manager) is shared.
function start_module(AServer: TRALServer): Boolean; cdecl;
begin
  if gModule = nil then
    gModule := TModuleTest.Create(nil);
  // linking the module to the server is what makes its routes answer
  gModule.Server := AServer;
  Result := True;
end;

function desc_module: PAnsiChar; cdecl;
begin
  Result := 'Test module';
end;

procedure stop_module; cdecl;
begin
  if gModule = nil then
    Exit;
  gModule.Server := nil;
  FreeAndNil(gModule);
end;

exports
  start_module,
  desc_module,
  stop_module;

begin
  gModule := nil;
end.
