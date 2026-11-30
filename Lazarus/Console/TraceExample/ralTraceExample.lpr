program ralTraceExample;

{ Trace: TRALTracePlugin reads the traceparent header (W3C Trace Context) or
  starts a trace, gives the id to the request (ARequest.TraceId) and answers
  traceresponse. The log and the problem+json carry the same id, and the next
  RAL service continues the trace. The basics of a server are in
  ConsoleApplication; here the server runs in memory (InProc). }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALObservability, RALParams;

type
  TApp = class
    procedure Who(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Who(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'handled in trace ' + ARequest.TraceId, rctTEXTPLAIN);
end;

procedure Call(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
  vParam: TRALParam;
begin
  vResp := nil;
  AClient.Get('who', vResp);
  try
    WriteLn(AWhat, ': ', string(vResp.ResponseText));
    vParam := vResp.Params.GetKind['traceresponse', rpkHEADER];
    if vParam <> nil then
      WriteLn('   traceresponse: ', string(vParam.AsString));
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vCaller, vStranger: TRALClient;
  vTrace: TRALTracePlugin;
  vApp: TApp;
begin
  vServer := TRALInProcServer.Create(nil);
  vCaller := TRALClient.Create(nil);
  vStranger := TRALClient.Create(nil);
  vTrace := TRALTracePlugin.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'trace';
    vServer.CreateRoute('who', vApp.Who).Allow([amGET]);

    // 1. the plugin: no export, the id only travels
    vTrace.ServiceName := 'trace-example';
    vTrace.Server := vServer;
    vServer.Active := True;

    vCaller.EngineType := 'InProc';
    vCaller.BaseURL.Text := 'inproc://trace';
    vStranger.EngineType := 'InProc';
    vStranger.BaseURL.Text := 'inproc://trace';

    // 2. a caller that already has a trace: the server continues it
    vCaller.Request.AddHeader('traceparent',
      '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01');
    Call(vCaller, 'with traceparent');

    // 3. a caller without one: the server starts a new trace
    Call(vStranger, 'without');
  finally
    vTrace.Free;
    vServer.Free;
    vCaller.Free;
    vStranger.Free;
    vApp.Free;
  end;
end.
