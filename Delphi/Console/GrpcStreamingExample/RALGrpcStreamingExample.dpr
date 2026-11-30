program RALGrpcStreamingExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALTypes, RALServer, RALClient, RALProtobuf, RALGrpc, RALGrpcModule, RALGrpcClient,
  Counter in 'Counter.pas';

// The three kinds of gRPC stream (counter.proto, written by tools/ralprotoc). The
// server and the client run in this program, so both ends of each stream show. The
// unary call and the basics of a server are in GrpcExample.

type
  TCounter = class(TCounterServiceBase)
  protected
    // 1. server streaming: one request, the service sends as many replies as it likes
    procedure Count(ARequest: TCountRequest; ACall: TRALGrpcServerCall); override;
    // 2. client streaming: the service reads every request, then returns one reply
    function Sum(ACall: TRALGrpcServerCall): TTotal; override;
    // 3. bidirectional streaming: it reads the requests and answers each of them
    procedure Double(ACall: TRALGrpcServerCall); override;
  end;

  TPrinter = class
  public
    procedure Reply(ASender: TObject; AMessage: TRALProtoMessage; var ACancel: Boolean);
  end;

procedure TCounter.Count(ARequest: TCountRequest; ACall: TRALGrpcServerCall);
var
  I: Integer;
  Number: TNumber;
begin
  for I := 1 to ARequest.Upto do
  begin
    Number := TNumber.Create;
    try
      Number.Value := I;
      // Send returns False when the client went away
      if not ACall.Send(Number) then
        Exit;
    finally
      Number.Free;
    end;
  end;
end;

function TCounter.Sum(ACall: TRALGrpcServerCall): TTotal;
var
  Number: TRALProtoMessage;
begin
  Result := TTotal.Create;
  // Receive gives the next request and nil after the last; the caller frees it
  Number := ACall.Receive;
  while Number <> nil do
  begin
    Result.Sum := Result.Sum + TNumber(Number).Value;
    Result.Count := Result.Count + 1;
    Number.Free;
    Number := ACall.Receive;
  end;
end;

procedure TCounter.Double(ACall: TRALGrpcServerCall);
var
  Number: TRALProtoMessage;
  Reply: TNumber;
begin
  Number := ACall.Receive;
  while Number <> nil do
  begin
    Reply := TNumber.Create;
    try
      Reply.Value := TNumber(Number).Value * 2;
      ACall.Send(Reply);
    finally
      Reply.Free;
      Number.Free;
    end;
    Number := ACall.Receive;
  end;
end;

procedure TPrinter.Reply(ASender: TObject; AMessage: TRALProtoMessage; var ACancel: Boolean);
begin
  Write(' ', TNumber(AMessage).Value);
end;

var
  Server: TRALServer;
  Module: TRALGrpcModule;
  Http: TRALClient;
  Stub: TCounterClient;
  Printer: TPrinter;
  CountRequest: TCountRequest;
  Numbers: TNumberList;
  Total: TTotal;
  I: Integer;
begin
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Module := TRALGrpcModule.Create(nil);
  Http := TRALClient.Create(nil);
  Stub := TCounterClient.Create(nil);
  Printer := TPrinter.Create;
  CountRequest := TCountRequest.Create;
  Numbers := TNumberList.Create;
  try
    Module.AddService(TCounter.Create);
    Module.Server := Server;
    Server.Port := 8000;
    Server.Start;

    {$IFDEF FPC}
    Http.EngineType := 'fpHTTP';
    {$ELSE}
    Http.EngineType := 'Indy';
    {$ENDIF}
    Http.BaseURL.Text := 'http://127.0.0.1:8000';
    Stub.Client := Http;
    Stub.Protocol := gpWeb;

    // 1. server streaming: each reply reaches the handler as it arrives
    CountRequest.Upto := 5;
    Write('Count(5):');
    Stub.Count(CountRequest, Printer.Reply);
    WriteLn;

    // 2. client streaming: a list of requests, one reply
    for I := 1 to 4 do
      Numbers.Add.Value := I * 10;
    Total := Stub.Sum(Numbers);
    try
      WriteLn('Sum(10, 20, 30, 40) = ', Total.Sum, ' of ', Total.Count, ' numbers');
    finally
      Total.Free;
    end;

    // 3. bidirectional streaming: a list of requests, a reply for each
    Write('Double(10, 20, 30, 40):');
    Stub.Double(Numbers, Printer.Reply);
    WriteLn;
  finally
    Server.Stop;
    Numbers.Free;
    CountRequest.Free;
    Printer.Free;
    Stub.Free;
    Http.Free;
    Module.Free;
    Server.Free;
  end;
end.
