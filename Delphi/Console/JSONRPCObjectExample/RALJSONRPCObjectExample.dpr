program RALJSONRPCObjectExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  Classes, SysUtils,
  RALTypes, RALServer, RALClient, RALInProc,
  RALJSONRPC, RALJSONRPCObjects, RALJSONRPCModule, RALJSONRPCClient;

// A whole object as a JSON-RPC service: the public methods of the class become
// JSON-RPC methods by extended RTTI, so no handler is written for each one. It exists
// only on Delphi 2010 and later (RALHasExtRTTI; Lazarus has no equivalent, see
// JSONRPCExample for the method-by-method way). The server runs in memory (InProc),
// the basics of a server are in ConsoleApplication.

type
  TCalculator = class
  public
    function Sum(A, B: Integer): Integer;
    function Divide(A, B: Integer): Double;
  end;

function TCalculator.Sum(A, B: Integer): Integer;
begin
  Result := A + B;
end;

function TCalculator.Divide(A, B: Integer): Double;
begin
  if B = 0 then
    // the code, the message and (optional) data as JSON text
    raise ERALJSONRPCError.CreateRPC(-1, 'Division by zero', '{"divisor": 0}');
  Result := A / B;
end;

var
  vServer: TRALInProcServer;
  vModule: TRALJSONRPCModule;
  vClient: TRALClient;
  vRPC: TRALJSONRPCClient;
  vCalc: TCalculator;
begin
  vCalc := TCalculator.Create;
  vServer := TRALInProcServer.Create(nil);
  vModule := TRALJSONRPCModule.Create(nil);
  vClient := TRALClient.Create(nil);
  vRPC := TRALJSONRPCClient.Create(nil);
  try
    vServer.ServerName := 'calc';
    vModule.Server := vServer;

    // 1. expose the object: one JSON-RPC method per public method, named 'calc.Sum'
    // and 'calc.Divide' (the prefix is optional); the types come from the RTTI
    RALJSONRPCRegisterObject(vModule.Dispatcher, vCalc, 'calc');
    vServer.Active := True;

    // 2. the client calls them by name, like any JSON-RPC method
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://calc';
    vRPC.Client := vClient;
    WriteLn('calc.Sum(2, 3)     = ', vRPC.CallText('calc.Sum', '[2, 3]'));
    WriteLn('calc.Divide(10, 4) = ', vRPC.CallText('calc.Divide', '{"A": 10, "B": 4}'));

    // 3. the error the method raised comes back as the same exception
    try
      vRPC.CallText('calc.Divide', '[1, 0]');
    except
      on E: ERALJSONRPCError do
        WriteLn('calc.Divide(1, 0)  = error ', E.Code, ' "', E.Message, '" data ', E.Data);
    end;

    // 4. unregister before the object is freed
    RALJSONRPCUnregisterObject(vModule.Dispatcher, vCalc);
    vServer.Active := False;
  finally
    vRPC.Free;
    vClient.Free;
    vModule.Free;
    vServer.Free;
    vCalc.Free;
  end;
end.
