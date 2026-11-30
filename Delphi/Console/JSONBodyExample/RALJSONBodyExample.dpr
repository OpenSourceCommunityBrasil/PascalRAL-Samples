program RALJSONBodyExample;

{ A JSON body read as params. The basics of a server are in ConsoleApplication;
  here only the plugin and a probe that posts the same body twice. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALContent, RALParams;

type
  TDemo = class
    procedure Hello(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Hello(ARequest: TRALRequest; AResponse: TRALResponse);
var
  vParam: TRALParam;
  vName: StringRAL;
begin
  vName := '(no name param)';
  vParam := ARequest.ParamByName('name');
  if vParam <> nil then
    vName := vParam.AsString;
  AResponse.Answer(HTTP_OK, 'hello ' + vName, rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  AClient.Request.AddBody('{"name":"Ana"}', rctAPPLICATIONJSON);
  vResp := nil;
  AClient.Post('hello', vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode, ' ', string(vResp.ResponseText));
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vJSON: TRALJSONBodyPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'jsonbody';
    vServer.CreateRoute('hello', vDemo.Hello).Allow([amPOST]);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://jsonbody';
    vServer.Active := True;
    Probe(vClient, 'no plugin');

    // 1. The plugin turns each member of a JSON object body into a param, as
    //    a form field would be; the body stays whole in Body as well.
    vJSON := TRALJSONBodyPlugin.Create(vServer);
    vJSON.Server := vServer;
    Probe(vClient, 'with the plugin');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
