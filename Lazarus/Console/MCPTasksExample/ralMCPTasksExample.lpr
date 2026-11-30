program ralMCPTasksExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALTypes, RALJson, RALJSONRPC, RALServer, RALClient, RALMCPServer, RALMCPModule, RALMCPClient;

// A slow MCP tool that runs as a task: the call answers at once with a task id, the tool
// keeps running on a thread of its own and the client asks tasks/get until it finishes
// (extension io.modelcontextprotocol/tasks). The basics of an MCP server are in
// MCPExample, which uses the same engine; the program serves and calls itself.

type
  TTools = class
  public
    // runs on a task thread: never write to the console in it
    procedure Slow(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
  end;

procedure TTools.Slow(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
var
  I, Steps: Integer;
begin
  Steps := ACall.Argument('steps').AsInt64;
  for I := 1 to Steps do
  begin
    if ACall.Cancelled then // tasks/cancel, or the server stopping
      Exit;
    Sleep(300);
  end;
  AResult.AddText(StringRAL('worked ' + IntToStr(Steps) + ' steps'));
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

// starts the tool and answers the task id; a refusal comes back as an exception
function StartTask(AMCP: TRALMCPClient; const ALabel: string): string;
var
  Args: TRALJSON;
  Res: TRALJSONObject;
begin
  Result := '';
  Args := TRALJSON.ParseJSON('{"steps": 3}');
  try
    try
      Res := AMCP.CallTool('slow', Args);
      try
        Result := string(Res.Find('taskId').AsString);
        WriteLn(ALabel, ': task ', Copy(Result, 1, 8), '..., status ',
          string(Res.Find('status').AsString));
      finally
        Res.Free;
      end;
    except
      on E: Exception do
        WriteLn(ALabel, ': refused, ', E.Message);
    end;
  finally
    Args.Free;
  end;
end;

// 4. tasks/get until the status is a final one
procedure WaitTask(AMCP: TRALMCPClient; const ATaskId, ALabel: string);
var
  Params: TRALJSONObject;
  Res: TRALJSONObject;
  Status: string;
begin
  repeat
    Sleep(250);
    Params := TRALJSONObject.Create;
    Params.Add('taskId', StringRAL(ATaskId));
    Res := AMCP.Request('tasks/get', Params, StringRAL(ATaskId)); // Mcp-Name is the id
    try
      Status := string(Res.Find('status').AsString);
      WriteLn(ALabel, ': tasks/get = ', Status);
      if Status = 'completed' then
        WriteLn(ALabel, ': ', string(Res.Find('result').AsObject.Find('content').AsArray
          .Items[0].AsObject.Get('text').AsString));
    finally
      Res.Free;
    end;
  until Status <> 'working';
end;

var
  Tools: TTools;
  Server: TRALServer;
  Http: TRALClient;
  MCP: TRALMCPServer;
  Module: TRALMCPModule;
  Client: TRALMCPClient;
  Tool: TRALMCPTool;
  A, B: string;
begin
  Tools := TTools.Create;
  MCP := TRALMCPServer.Create(nil);
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Module := TRALMCPModule.Create(nil);
  Http := TRALClient.Create(nil);
  Client := TRALMCPClient.Create(nil);
  try
    MCP.ServerName := 'MCPTasksExample';
    MCP.ServerVersion := '1.0';

    // 1. a tool that runs as a task, and how many tasks may run: at once on the server
    // and, for a caller the server knows (an authenticated one), for each caller
    Tool := MCP.Tools.AddTool('slow', 'Works for a few steps', Tools.Slow);
    Tool.Params.AddParam('steps', mptInteger, 'how many steps of 300 ms');
    Tool.RunAsTask := True;
    MCP.MaxTasks := 2;
    MCP.MaxTasksPerCaller := 1;

    Module.MCPServer := MCP;
    Module.Server := Server;
    Server.Port := PortOption;
    Server.Active := True;
    WriteLn('MCP server on port ', Server.Port, ', at ', string(Module.Path));

    // 2. the client says it understands tasks; without it the call would only
    // answer when the tool finished
    Http.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    Http.BaseURL.Text := 'http://127.0.0.1:' + IntToStr(Server.Port);
    Client.Client := Http;
    Client.Capabilities := '{"extensions":{"io.modelcontextprotocol/tasks":{}}}';

    // 3. each call answers with a task at once; two run, the third passes MaxTasks
    A := StartTask(Client, 'call 1');
    B := StartTask(Client, 'call 2');
    StartTask(Client, 'call 3');

    // 4. follow the tasks until they finish
    if A <> '' then
      WaitTask(Client, A, 'task 1');
    if B <> '' then
      WaitTask(Client, B, 'task 2');
    Server.Active := False;
  finally
    Client.Free;
    Http.Free;
    Module.Free;
    Server.Free;
    MCP.Free;
    Tools.Free;
  end;
end.
