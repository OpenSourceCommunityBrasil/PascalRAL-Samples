program RALGrpcClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALIndyClient,{$ENDIF}
  RALTypes, RALClient, RALProtobuf, RALGrpc, RALGrpcClient,
  Greeter in 'Greeter.pas';

// A gRPC client: the generated TGreeterClient (greeter.proto, written by
// tools/ralprotoc) calls a server through a TRALClient. Run GrpcExample first; the
// server comes from RAL_GRPC_HOST and RAL_GRPC_PORT (default 127.0.0.1:8000).

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  URL: string;
  Http: TRALClient;
  Stub: TGreeterClient;
  Request: THelloRequest;
  Reply: THelloReply;
begin
  Http := TRALClient.Create(nil);
  Stub := TGreeterClient.Create(nil);
  Request := THelloRequest.Create;
  try
    // 1. the transport: any RAL client engine, pointed at the server
    {$IFDEF FPC}
    Http.EngineType := 'fpHTTP';
    {$ELSE}
    Http.EngineType := 'Indy';
    {$ENDIF}
    URL := 'http://' + Env('RAL_GRPC_HOST', '127.0.0.1') + ':' + Env('RAL_GRPC_PORT', '8000');
    Http.BaseURL.Text := URL;

    // 2. the generated client sends its calls through it; gpWeb is gRPC-Web
    Stub.Client := Http;
    Stub.Protocol := gpWeb;

    // 3. one call, one request message, one reply message
    Request.Name := 'Ana';
    try
      Reply := Stub.SayHello(Request);
    except
      on E: Exception do
      begin
        WriteLn('No answer from ', URL, ': ', E.Message);
        WriteLn('Run GrpcExample first.');
        Exit;
      end;
    end;
    try
      WriteLn('SayHello(', string(Request.Name), ') = ', string(Reply.Message));
    finally
      Reply.Free;
    end;
  finally
    Request.Free;
    Stub.Free;
    Http.Free;
  end;
end.
