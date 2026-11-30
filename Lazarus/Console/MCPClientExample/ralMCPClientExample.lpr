program ralMCPClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALIndyClient,{$ENDIF}
  RALTypes, RALJson, RALClient, RALMCPClient;

// An MCP client (package RALModuleMCPPackage): it lists and calls the tools of an
// MCP server, reads a resource and gets a prompt. Run MCPExample first; the server
// comes from RAL_MCP_HOST and RAL_MCP_PORT (default 127.0.0.1:8000, path /mcp).

type
  TAnswers = class
  public
    // the server asked for an input (elicitation): this is the user's answer
    procedure Input(Sender: TObject; const AKey: StringRAL; ARequest: TRALJSON;
      var AResponse: TRALJSON);
  end;

procedure TAnswers.Input(Sender: TObject; const AKey: StringRAL; ARequest: TRALJSON;
  var AResponse: TRALJSON);
begin
  AResponse := TRALJSON.ParseJSON('{"action":"accept","content":{"name":"Maria"}}');
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

procedure CallTool(AMCP: TRALMCPClient; const AName, AArguments: string);
var
  Args: TRALJSON;
  Res: TRALJSONObject;
begin
  Args := TRALJSON.ParseJSON(StringRAL(AArguments));
  try
    Res := AMCP.CallTool(StringRAL(AName), Args);
    try
      WriteLn(AName, '(', AArguments, ') = ',
        string(Res.Find('content').AsArray.Items[0].AsObject.Get('text').AsString));
    finally
      Res.Free;
    end;
  finally
    Args.Free;
  end;
end;

var
  URL: string;
  Answers: TAnswers;
  Http: TRALClient;
  MCP: TRALMCPClient;
  List: TRALJSONArray;
  Res: TRALJSONObject;
  PromptArgs: TRALJSON;
begin
  Answers := TAnswers.Create;
  Http := TRALClient.Create(nil);
  MCP := TRALMCPClient.Create(nil);
  try
    // 1. the transport: a TRALClient pointed at the server; the module is at /mcp
    {$IFDEF FPC}
    Http.EngineType := 'fpHTTP';
    {$ELSE}
    Http.EngineType := 'Indy';
    {$ENDIF}
    URL := 'http://' + Env('RAL_MCP_HOST', '127.0.0.1') + ':' + Env('RAL_MCP_PORT', '8000');
    Http.BaseURL.Text := URL;
    MCP.Client := Http;

    // 2. say that this client can answer an input request, and how it answers
    MCP.Capabilities := '{"elicitation":{"form":{}}}';
    MCP.OnInputRequest := Answers.Input;

    try
      // 3. list the tools and call them
      List := MCP.ListTools;
      try
        WriteLn('tools listed: ', List.Count);
      finally
        List.Free;
      end;
      CallTool(MCP, 'sum', '{"a": 2, "b": 3}');
      CallTool(MCP, 'greet', '{"name": "John"}');
      // no name: the server asks for it and OnInputRequest answers
      CallTool(MCP, 'greet', '{}');

      // 4. read a resource and get a prompt
      Res := MCP.ReadResource('app://config');
      try
        WriteLn('app://config = ',
          string(Res.Find('contents').AsArray.Items[0].AsObject.Get('text').AsString));
      finally
        Res.Free;
      end;
      PromptArgs := TRALJSON.ParseJSON('{"code": "x := 1;"}');
      try
        Res := MCP.GetPrompt('review_code', PromptArgs);
        try
          WriteLn('review_code = ', string(Res.Find('messages').AsArray.Items[0].AsObject
            .Get('content').AsObject.Get('text').AsString));
        finally
          Res.Free;
        end;
      finally
        PromptArgs.Free;
      end;
    except
      on E: Exception do
        WriteLn('No answer from ', URL, ': ', E.Message, #10,
          'Run MCPExample first.');
    end;
  finally
    MCP.Free;
    Http.Free;
    Answers.Free;
  end;
end.
