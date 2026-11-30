program ralGrpcExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALProtobuf, RALGrpc, RALGrpcModule,
  Greeter in 'Greeter.pas';

// A gRPC server: TRALGrpcModule (packages RALModuleGrpcPackage and
// RALModuleProtobufPackage) serves the Greeter service of greeter.proto with one
// unary call. Greeter.pas was written by tools/ralprotoc: ralprotoc greeter.proto.
// The basics of a server are in ConsoleApplication. GrpcClientExample calls this one.

type
  // 1. the service: a subclass of the generated base, one method per rpc
  TGreeter = class(TGreeterServiceBase)
  protected
    function SayHello(ARequest: THelloRequest; ACall: TRALGrpcServerCall): THelloReply; override;
  end;

function TGreeter.SayHello(ARequest: THelloRequest; ACall: TRALGrpcServerCall): THelloReply;
begin
  // the reply is a new message; the module sends it and the caller of the rpc frees it
  Result := THelloReply.Create;
  Result.Message := 'Hello ' + ARequest.Name;
end;

function PortOption: Integer;
var
  I: Integer;
begin
  Result := 8000;
  for I := 1 to ParamCount do
    if Copy(ParamStr(I), 1, 7) = '--port=' then
      Result := StrToIntDef(Copy(ParamStr(I), 8, 10), Result);
end;

var
  Server: TRALServer;
  Module: TRALGrpcModule;
begin
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Module := TRALGrpcModule.Create(nil);
  try
    // 2. the module serves the service; it speaks gRPC-Web on any engine
    Module.AddService(TGreeter.Create);
    // 3. a message larger than this (4 MB by default) is refused
    Module.MaxMessageSize := 1024 * 1024;
    Module.Server := Server;

    Server.Port := PortOption;
    Server.Start;
    WriteLn('gRPC server on port ', Server.Port, ': demo.greet.Greeter/SayHello');
    WriteLn('Press ENTER to stop');
    ReadLn;
    Server.Stop;
  finally
    Module.Free;
    Server.Free;
  end;
end.
