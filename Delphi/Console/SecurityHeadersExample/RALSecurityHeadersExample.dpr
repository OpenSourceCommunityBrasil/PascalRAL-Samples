program RALSecurityHeadersExample;

{ The security headers of the answer. The basics of a server are in
  ConsoleApplication; here only the plugin and a probe that reads three headers. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALSecurity, RALParams;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

const
  cNames: array[0..2] of string =
    ('X-Content-Type-Options', 'X-Frame-Options', 'Referrer-Policy');

procedure Probe(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
  vParam: TRALParam;
  vInt: Integer;
  vName: string;
begin
  vResp := nil;
  AClient.Get('ping', vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode);
    for vInt := 0 to High(cNames) do
    begin
      vName := cNames[vInt];
      vParam := vResp.Params.GetKind[StringRAL(vName), rpkHEADER];
      if vParam = nil then
        WriteLn('  ', vName, ': (none)')
      else
        WriteLn('  ', vName, ': ', string(vParam.AsString));
    end;
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vHeaders: TRALSecurityHeadersPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'headers';
    vServer.CreateRoute('ping', vDemo.Ping);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://headers';
    vServer.Active := True;
    Probe(vClient, 'no plugin');

    // 1. The plugin adds the headers of its set to every answer; the default
    //    set is empty. (rshContentSecurityPolicy forbids a page everything:
    //    leave it off where a WebModule or Swagger serves pages.)
    vHeaders := TRALSecurityHeadersPlugin.Create(vServer);
    vHeaders.Headers := [rshContentTypeOptions, rshFrameOptions, rshReferrerPolicy];
    vHeaders.Server := vServer;
    Probe(vClient, 'with the plugin');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
