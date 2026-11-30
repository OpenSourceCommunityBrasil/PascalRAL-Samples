program RALMCPStdioExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMCPServer, RALMCPStdio;

// An MCP server (Model Context Protocol, how AI assistants call your code) over
// standard input and output, the transport an AI client uses when it starts your
// program itself (package RALModuleMCPPackage). Nothing but MCP messages may go to
// the standard output, so this program never writes to the console. The tools,
// resources and prompts are the same as over HTTP: see MCPExample.

type
  TTools = class
  public
    procedure Sum(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
    procedure Time(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
  end;

procedure TTools.Sum(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
begin
  AResult.AddText(StringRAL(IntToStr(ACall.Argument('a').AsInt64 + ACall.Argument('b').AsInt64)));
end;

procedure TTools.Time(Sender: TObject; ACall: TRALMCPCall; AResult: TRALMCPToolResult);
begin
  // progress is sent as a notification when the client asked for it
  ACall.Progress(1, 2, 'reading the clock');
  AResult.AddText(StringRAL(FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now)));
  ACall.Progress(2, 2);
end;

var
  Tools: TTools;
  MCP: TRALMCPServer;
  Stdio: TRALMCPStdio;
  Tool: TRALMCPTool;
begin
  Tools := TTools.Create;
  MCP := TRALMCPServer.Create(nil);
  Stdio := TRALMCPStdio.Create(nil);
  try
    MCP.ServerName := 'MCPStdioExample';
    MCP.ServerVersion := '1.0';
    Tool := MCP.Tools.AddTool('sum', 'Adds two integers', Tools.Sum);
    Tool.Params.AddParam('a', mptInteger, 'first number');
    Tool.Params.AddParam('b', mptInteger, 'second number');
    MCP.Tools.AddTool('time', 'The time of this computer', Tools.Time);

    // 1. the stdio transport reads one JSON-RPC message per line from the standard
    // input, answers on the standard output and returns when the input closes
    Stdio.Server := MCP;
    Stdio.Run;
  finally
    Stdio.Free;
    MCP.Free;
    Tools.Free;
  end;
end.
