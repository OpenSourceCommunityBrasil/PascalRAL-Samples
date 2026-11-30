program RALMethodOverrideExample;

{ X-HTTP-Method-Override: a POST that becomes DELETE. The basics of a server are in
  ConsoleApplication; here only the plugin and a probe. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALTraffic;

type
  TDemo = class
    procedure Remove(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Remove(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'item removed', rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  AClient.Request.AddHeader('X-HTTP-Method-Override', 'DELETE');
  vResp := nil;
  AClient.Post('item', vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode);
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vOverride: TRALMethodOverridePlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'override';
    vServer.CreateRoute('item', vDemo.Remove).Allow([amDELETE]);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://override';
    vServer.Active := True;
    Probe(vClient, 'POST with the header, no plugin');

    // 1. A POST with X-HTTP-Method-Override (or ?_method=) becomes that method
    //    before the route is chosen. Only the methods in Methods are taken.
    vOverride := TRALMethodOverridePlugin.Create(vServer);
    vOverride.Methods := [amPUT, amPATCH, amDELETE];
    vOverride.Server := vServer;
    Probe(vClient, 'POST with the header, with the plugin');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
