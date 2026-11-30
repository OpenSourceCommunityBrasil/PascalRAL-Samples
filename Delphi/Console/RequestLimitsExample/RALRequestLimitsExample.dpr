program RALRequestLimitsExample;

{ Refuses a request body above a size (413). The basics of a server are in
  ConsoleApplication; here only the plugin and a probe that posts two bodies. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALContent, RALCompress;

type
  TDemo = class
    procedure Save(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Save(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'saved', rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; ASize: Integer);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  AClient.Request.AddBody(StringRAL(StringOfChar('x', ASize)));
  vResp := nil;
  AClient.Post('save', vResp);
  try
    WriteLn('body of ', ASize, ' bytes -> ', vResp.StatusCode);
  finally
    FreeAndNil(vResp);
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vDemo: TDemo;
  vLimits: TRALLimitsPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'limits';
    vServer.CreateRoute('save', vDemo.Save).Allow([amPOST]);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://limits';
    // the size checked is the one that arrives: send it uncompressed
    vClient.CompressType := ctNone;

    // 1. A body above MaxRequestSize (bytes) is refused (413) before any
    //    handler or decoder sees it. Zero, the default, accepts any size.
    vLimits := TRALLimitsPlugin.Create(vServer);
    vLimits.MaxRequestSize := 1024;
    vLimits.Server := vServer;
    vServer.Active := True;
    Probe(vClient, 100);
    Probe(vClient, 5000);
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
