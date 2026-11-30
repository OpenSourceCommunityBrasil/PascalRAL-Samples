program RALJSONRPCBatchExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALServer, RALClient, RALTypes, RALJson, RALInProc,
  RALJSONRPC, RALJSONRPCModule, RALJSONRPCClient;

// A JSON-RPC batch sends several calls in one POST and gets the answers in one
// reply: fewer round trips. The server needs nothing for it (the module reads the
// array and answers each call); the client collects the calls in a TRALJSONRPCBatch.
// The basics of the module and of the client are in JSONRPCExample; here everything
// runs in memory (InProc).

type
  TMethods = class
  public
    procedure Sum(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
    procedure Greeting(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
    procedure Fail(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
  end;

procedure TMethods.Sum(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  AResult.SetInteger(ARequest.Param('a').AsInt64 + ARequest.Param('b').AsInt64);
end;

procedure TMethods.Greeting(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  AResult.SetString('Hello, ' + ARequest.Param('name').AsString + '!');
end;

procedure TMethods.Fail(Sender: TObject; ARequest: TRALJSONRPCRequest; AResult: TRALJSONRPCResult);
begin
  raise ERALJSONRPCError.CreateRPC(-1, 'Insufficient funds');
end;

var
  vServer: TRALInProcServer;
  vModule: TRALJSONRPCModule;
  vClient: TRALClient;
  vRPC: TRALJSONRPCClient;
  vMethods: TMethods;
  vMethod: TRALJSONRPCMethod;
  vBatch: TRALJSONRPCBatch;
  vParams: TRALJSON;
  vSum, vGreeting, vFail: IntegerRAL;
begin
  vMethods := TMethods.Create;
  vServer := TRALInProcServer.Create(nil);
  vModule := TRALJSONRPCModule.Create(nil);
  vClient := TRALClient.Create(nil);
  vRPC := TRALJSONRPCClient.Create(nil);
  try
    vServer.ServerName := 'jsonrpcbatch';
    vModule.Server := vServer;
    vMethod := vModule.Methods.AddMethod('sum', vMethods.Sum);
    vMethod.Params.AddParam('a', jptInteger);
    vMethod.Params.AddParam('b', jptInteger);
    vMethod := vModule.Methods.AddMethod('greeting', vMethods.Greeting);
    vMethod.Params.AddParam('name', jptString);
    vModule.Methods.AddMethod('fail', vMethods.Fail);
    // MaxBatch (1000 by default) is the most calls one POST may carry
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://jsonrpcbatch';
    vRPC.Client := vClient;

    // 1. the batch: Call returns the position of the call, to read its answer later
    vBatch := vRPC.NewBatch;
    try
      vParams := TRALJSON.ParseJSON('[7, 8]');
      try
        vSum := vBatch.Call('sum', vParams);
      finally
        vParams.Free;
      end;
      vGreeting := vBatch.Call('greeting', nil);   // no params: Invalid params
      vFail := vBatch.Call('fail');

      // 2. one POST for the three calls
      vBatch.Send;

      // 3. the answers, by position: a value or an error for each
      WriteLn('sum      = ', vBatch.Value(vSum).AsInt64);
      WriteLn('greeting = error ', vBatch.ErrorCode(vGreeting), ' ', vBatch.ErrorMessage(vGreeting));
      WriteLn('fail     = error ', vBatch.ErrorCode(vFail), ' ', vBatch.ErrorMessage(vFail));
    finally
      vBatch.Free;
    end;
  finally
    vRPC.Free;
    vClient.Free;
    vModule.Free;
    vServer.Free;
    vMethods.Free;
  end;
end.
