program RALAnonRoutesExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}
{$IFDEF FPC}
  // PascalRAL.inc is not on an FPC project's include path: same rule, FPC 3.3 and later
  {$IF Defined(VER2) or Defined(VER3_0) or Defined(VER3_2)}
  {$ELSE}
    {$DEFINE RALHasAnonMethods}
  {$IFEND}
{$ELSE}
  {$I PascalRAL.inc}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALRequest, RALResponse, RALClient, RALInProc,
  RALServer
  {$IFDEF RALHasAnonMethods}, RALRoutesAnon{$ENDIF};

// Anonymous routes with PascalRAL, on the InProc engine (no port opened): the handler
// is written inline, where the route is declared. The sugar is the unit RALRoutesAnon,
// whose whole content exists only where the compiler has anonymous methods (Delphi 2010+
// and FPC 3.3+); on FPC 3.2 the unit compiles empty and CreateRoute is the way.
// The basics of a server are in ConsoleApplication.

procedure Show(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
begin
  AClient.Get(StringRAL(APath), vResp);
  try
    if vResp.StatusCode = HTTP_OK then
      WriteLn('GET ', APath, ' -> ', vResp.StatusCode, ' ', string(vResp.ResponseText))
    else
      WriteLn('GET ', APath, ' -> ', vResp.StatusCode);
  finally
    vResp.Free;
  end;
end;

var
  FServer: TRALInProcServer;
  FClient: TRALClient;
begin
{$IFDEF RALHasAnonMethods}
  FServer := TRALInProcServer.Create(nil);
  FClient := TRALClient.Create(nil);
  try
    FServer.ServerName := 'anon';
    // 1. Get, Post, Put, Patch and Delete take the handler as an anonymous procedure
    FServer.Get('/ping',
      procedure(ARequest: TRALRequest; AResponse: TRALResponse)
      begin
        AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
      end);

    // 2. the handler sees what is around it (here, the server)
    FServer.Get('/hello',
      procedure(ARequest: TRALRequest; AResponse: TRALResponse)
      begin
        AResponse.Answer(HTTP_OK, 'hello, ' + FServer.ServerName, rctTEXTPLAIN);
      end);

    // 3. Map takes the methods; every call returns the route, so it chains
    FServer.Map('/echo', [amPOST, amPUT],
      procedure(ARequest: TRALRequest; AResponse: TRALResponse)
      begin
        AResponse.Answer(HTTP_OK, ARequest.Params.AsString, rctTEXTPLAIN);
      end).Description.Text := 'answers what came';

    FServer.Active := True;
    FClient.EngineType := 'InProc';
    FClient.BaseURL.Text := 'inproc://anon';
    // 4. /echo has a route, but not for GET (405); /nothing has none (404)
    Show(FClient, '/ping');
    Show(FClient, '/hello');
    Show(FClient, '/echo');
    Show(FClient, '/nothing');
    FServer.Active := False;
  finally
    FClient.Free;
    FServer.Free;
  end;
{$ELSE}
  WriteLn('This compiler has no anonymous methods (FPC 3.2): use CreateRoute.');
{$ENDIF}
end.
