program ralMCPExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALJson, RALServer, RALMCPServer, RALMCPModule;

// An MCP server (Model Context Protocol, how AI assistants call your code) over
// HTTP: tools the assistant may call, a resource it may read and a prompt it may
// use (packages RALModuleMCPPackage and RALModuleJSONRPCPackage). The basics of a
// server are in ConsoleApplication; MCPClientExample calls this one and
// MCPStdioExample serves the same kind of tools through standard input and output.

type
  TTools = class
  public
    // the handlers run on the server's threads: never write to the console in them
    procedure Sum(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
    procedure Greet(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
    procedure ReadConfig(Sender: TObject; ACall: TRALMCPCall; AContents: TRALMCPResourceContents);
    procedure Review(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPPromptResult);
  end;

procedure TTools.Sum(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
begin
  AResult.AddText(StringRAL(IntToStr(ACall.Argument('a').AsInt64 + ACall.Argument('b').AsInt64)));
end;

procedure TTools.Greet(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
var
  Answer: TRALJSON;
  Name: string;
begin
  if ACall.Argument('name') <> nil then
    Name := string(ACall.Argument('name').AsString)
  else
  begin
    // without the name the call ends asking the client for it (elicitation); the
    // client answers and calls again, and then InputResponse has the answer
    Answer := ACall.InputResponse('name');
    if Answer = nil then
    begin
      ACall.Elicit('name', 'What is your name?',
        TRALJSONObject(TRALJSON.ParseJSON(
          '{"type":"object","properties":{"name":{"type":"string"}},"required":["name"]}')));
      Exit;
    end;
    Name := string(Answer.AsObject.Get('content').AsObject.Get('name').AsString);
  end;
  AResult.AddText(StringRAL('Hello, ' + Name + '!'));
end;

procedure TTools.ReadConfig(Sender: TObject; ACall: TRALMCPCall;
  AContents: TRALMCPResourceContents);
begin
  AContents.AddText('{"mode": "example", "version": 1}', 'application/json');
end;

procedure TTools.Review(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPPromptResult);
begin
  AResult.Description := 'Code review';
  AResult.AddText('user', 'Review the code below and point out errors:' + #10 +
    ACall.Argument('code').AsString);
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
  Tools: TTools;
  Server: TRALServer;
  MCP: TRALMCPServer;
  Module: TRALMCPModule;
  Tool: TRALMCPTool;
begin
  Tools := TTools.Create;
  MCP := TRALMCPServer.Create(nil);
  {$IFDEF FPC}
  Server := TRALfpHttpServer.Create(nil);
  {$ELSE}
  Server := TRALIndyServer.Create(nil);
  {$ENDIF}
  Module := TRALMCPModule.Create(nil);
  try
    MCP.ServerName := 'MCPExample';
    MCP.ServerVersion := '1.0';

    // 1. a tool: a name, what it does for the assistant, its parameters and a handler
    Tool := MCP.Tools.AddTool('sum', 'Adds two integers', Tools.Sum);
    Tool.Params.AddParam('a', mptInteger, 'first number');
    Tool.Params.AddParam('b', mptInteger, 'second number');
    Tool := MCP.Tools.AddTool('greet', 'Greets someone; asks the name when it is missing',
      Tools.Greet);
    Tool.Params.AddParam('name', mptString, 'who to greet', False);

    // 2. a resource (data the assistant reads) and a prompt (a ready-made request)
    MCP.Resources.AddResource('app://config', 'config',
      Tools.ReadConfig, 'application/json');
    MCP.Prompts.AddPrompt('review_code', 'Asks for a code review',
      Tools.Review).Arguments.AddArgument('code', True, 'the code to review');

    // 3. the HTTP module serves it at /mcp. A browser page may call it only from
    // this machine, or from the origins listed here
    Module.MCPServer := MCP;
    Module.AllowedOrigins.Add('https://app.example.com');
    Module.Server := Server;

    Server.Port := PortOption;
    Server.Start;
    WriteLn('MCP server on port ', Server.Port, ', at ', string(Module.Path));
    WriteLn('Press ENTER to stop');
    ReadLn;
    Server.Stop;
  finally
    Module.Free;
    Server.Free;
    MCP.Free;
    Tools.Free;
  end;
end.
