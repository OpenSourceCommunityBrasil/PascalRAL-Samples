program RALJSONRPCExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALServer, RALClient, RALTypes, RALJson,
  RALJSONRPC, RALJSONRPCModule, RALJSONRPCClient;

// JSON-RPC 2.0 calls a procedure of the server by name, with the parameters as JSON,
// over one POST route. TRALJSONRPCModule answers, TRALJSONRPCClient calls. The basics
// of a server are in ConsoleApplication. The program calls its own server and exits;
// with --serve it stays up (ENTER ends it) for curl. Several calls in one POST are in
// JSONRPCBatchExample.

type
  TMethods = class
  public
    // the methods run on server threads: do not write to the console from them
    Notifications: Integer;
    procedure Now(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
    procedure Fail(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
    procedure Greeting(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
    procedure Sum(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
  end;

procedure TMethods.Now(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  AResult.SetString(StringRAL(FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', SysUtils.Now)));
end;

procedure TMethods.Fail(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  // the code, the message and (optional) data as JSON text
  raise ERALJSONRPCError.CreateRPC(-1, 'Insufficient funds', '{"balance": 10}');
end;

procedure TMethods.Greeting(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  if ARequest.IsNotification then
    Inc(Notifications) // a notification: nobody waits for an answer
  else
    AResult.SetString('Hello, ' + ARequest.Param('name').AsString + '!');
end;

procedure TMethods.Sum(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  // by name ({"a":2,"b":3}) or by position ([2,3]): the declared Param finds both
  AResult.SetInteger(ARequest.Param('a').AsInt64 + ARequest.Param('b').AsInt64);
end;

procedure CallAll(ARPC: TRALJSONRPCClient; AMethods: TMethods);
var
  vParams, vResult: TRALJSON;
begin
  // Call: params as TRALJSON (an object or an array); the result is yours to free
  vParams := TRALJSON.ParseJSON('{"a": 2, "b": 3}');
  try
    vResult := ARPC.Call('sum', vParams);
    try
      WriteLn('sum(2, 3)        = ', vResult.AsInt64);
    finally
      vResult.Free;
    end;
  finally
    vParams.Free;
  end;

  // CallText: params and result as JSON text; by position this time
  WriteLn('sum([10, 20])    = ', ARPC.CallText('sum', '[10, 20]'));
  WriteLn('greeting         = ', ARPC.CallText('greeting', '{"name": "Maria"}'));
  WriteLn('now              = ', ARPC.CallText('now'));

  // an ERALJSONRPCError of the server comes back as the same exception
  try
    ARPC.Call('fail');
  except
    on E: ERALJSONRPCError do
      WriteLn('fail             = error ', E.Code, ' "', E.Message, '" data ', E.Data);
  end;

  // wrong params are refused before the method runs: Invalid params
  try
    ARPC.CallText('sum', '["x", 1]');
  except
    on E: ERALJSONRPCError do
      WriteLn('sum("x", 1)      = error ', E.Code, ' "', E.Message, '"');
  end;

  // a notification has no id and gets no answer
  vParams := TRALJSON.ParseJSON('{"name": "John"}');
  try
    ARPC.Notify('greeting', vParams);
  finally
    vParams.Free;
  end;
  WriteLn('notification     = sent, the server counted ', AMethods.Notifications);
end;

var
  vServer: TRALServer;
  vModule: TRALJSONRPCModule;
  vClient: TRALClient;
  vRPC: TRALJSONRPCClient;
  vMethods: TMethods;
  vMethod: TRALJSONRPCMethod;
begin
  vMethods := TMethods.Create;
  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  vModule := TRALJSONRPCModule.Create(nil);
  vClient := TRALClient.Create(nil);
  vRPC := TRALJSONRPCClient.Create(nil);
  try
    // 1. the module answers POST /rpc (Path changes it)
    vModule.Server := vServer;

    // 2. the methods; declared params are checked (count and type) before the method
    vMethod := vModule.Methods.AddMethod('sum', vMethods.Sum, 'adds two integers');
    vMethod.Params.AddParam('a', jptInteger);
    vMethod.Params.AddParam('b', jptInteger);
    vMethod := vModule.Methods.AddMethod('greeting', vMethods.Greeting);
    vMethod.Params.AddParam('name', jptString);
    vModule.Methods.AddMethod('now', vMethods.Now);
    vModule.Methods.AddMethod('fail', vMethods.Fail);
    vServer.Port := 8000;
    vServer.Active := True;
    WriteLn('JSON-RPC at http://localhost:8000', string(vModule.Path));

    // 3. the client: a TRALClient for the address, a TRALJSONRPCClient over it
    vClient.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    vClient.BaseURL.Text := 'http://127.0.0.1:8000';
    vRPC.Client := vClient;
    CallAll(vRPC, vMethods);

    if ParamStr(1) = '--serve' then
    begin
      WriteLn('Press ENTER to finish');
      ReadLn;
    end;
    vServer.Active := False;
  finally
    vRPC.Free;
    vClient.Free;
    vModule.Free;
    vServer.Free;
    vMethods.Free;
  end;
end.
