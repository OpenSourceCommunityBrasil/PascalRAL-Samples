program RALIPListExample;

{ Black list and white list of client addresses. The basics of a server are in
  ConsoleApplication; here only the two plugins and a probe that asks twice. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALSecurity;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure Probe(AClient: TRALClient; const AWhat: string);
var
  vResp: TRALResponse;
begin
  vResp := nil;
  AClient.Get('ping', vResp);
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
  vBlack: TRALBlackListPlugin;
  vWhite: TRALWhiteListPlugin;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vDemo := TDemo.Create;
  try
    vServer.ServerName := 'iplist';
    vServer.CreateRoute('ping', vDemo.Ping);
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://iplist';

    // 1. A black list refuses (403) the addresses in it; InProc says 127.0.0.1.
    vBlack := TRALBlackListPlugin.Create(vServer);
    vBlack.Server := vServer;
    vServer.Active := True;
    Probe(vClient, 'no list yet');
    vBlack.IPList.Add('127.0.0.1');
    Probe(vClient, 'black list has 127.0.0.1');

    // 2. A white list is a pass: its addresses skip the black list.
    vWhite := TRALWhiteListPlugin.Create(vServer);
    vWhite.Server := vServer;
    vWhite.IPList.Add('127.0.0.1');
    Probe(vClient, 'also on the white list');

    // 3. Take it off the white list and the black list judges again.
    vWhite.IPList.Clear;
    Probe(vClient, 'off the white list');
  finally
    vDemo.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
