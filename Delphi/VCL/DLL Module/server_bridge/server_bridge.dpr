program server_bridge;

// The bridge: a server that loads a module from a library (DLL) and hands it
// the server. It knows nothing of the module but the contract of module_sample:
// start_module, desc_module and stop_module. The basics of a server are in
// ConsoleApplication.
//
// Windows: pass the DLL as the first argument (default module_sample.dll).
// Build this program and the library with the runtime package PascalRAL.

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  // the host and the library must share one memory manager: on Delphi the
  // runtime packages do it; on FPC cmem, first in the uses of both
  {$IFDEF FPC}cmem,{$ENDIF}
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}dynlibs, RALfpHTTPServer,{$ELSE}Winapi.Windows, RALIndyServer,{$ENDIF}
  RALServer;

type
  // 1. the contract with the module, the same three functions it exports
  TStartModule = function(AServer: TRALServer): Boolean; cdecl;
  TDescModule = function: PAnsiChar; cdecl;
  TStopModule = procedure; cdecl;

const
  {$IFDEF MSWINDOWS}
  DEFAULT_MODULE = 'module_sample.dll';
  {$ELSE}
  DEFAULT_MODULE = 'libmodule_sample.so';
  {$ENDIF}

var
  vServer: TRALServer;
  vLib: {$IFDEF FPC}TLibHandle{$ELSE}HMODULE{$ENDIF};
  vFile: string;
  vStart: TStartModule;
  vDesc: TDescModule;
  vStop: TStopModule;
begin
  if ParamCount > 0 then
    vFile := ParamStr(1)
  else
    vFile := DEFAULT_MODULE;
  vFile := ExpandFileName(vFile);

  // 2. load the library and look the three functions up by name
  vLib := SafeLoadLibrary(vFile);
  if vLib = 0 then
  begin
    WriteLn('cannot load ', vFile);
    Exit;
  end;
  vStart := TStartModule(GetProcAddress(vLib, 'start_module'));
  vDesc := TDescModule(GetProcAddress(vLib, 'desc_module'));
  vStop := TStopModule(GetProcAddress(vLib, 'stop_module'));
  if not (Assigned(vStart) and Assigned(vDesc) and Assigned(vStop)) then
  begin
    WriteLn(vFile, ' is not a RAL module');
    FreeLibrary(vLib);
    Exit;
  end;

  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  try
    // 3. hand the server to the module: its routes join the server's
    if vStart(vServer) then
      WriteLn('module loaded: ', vDesc());
    vServer.Start;
    WriteLn('server running on port ', vServer.Port, ' (try /ping)');
    WriteLn('press ENTER to end application...');
    ReadLn;
    // 4. the module leaves before the server stops and before the library goes
    vStop;
    vServer.Stop;
  finally
    vServer.Free;
  end;
  FreeLibrary(vLib);
end.
