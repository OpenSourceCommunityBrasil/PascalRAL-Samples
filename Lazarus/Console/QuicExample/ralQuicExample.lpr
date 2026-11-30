program ralQuicExample;

// QUIC between two RAL programs: a MsQuic server and a MsQuic client, here in
// one process. It is not HTTP/3: RAL puts its own frame on the QUIC streams, so
// both ends must be RAL. QUIC has no plain mode, hence the certificate (made by
// RALSelfSigned, the point of SelfSignedExample). The basics of a server are in
// ConsoleApplication.

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils{$IFNDEF FPC}, System.IOUtils{$ENDIF},
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  // 1. the engine units: the native binding, the server and the client
  MsQuic, RALMsQuicServer, RALMsQuicClient, RALSelfSigned;

type
  TDemo = class
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'pong over QUIC', rctTEXTPLAIN);
end;

var
  vDemo: TDemo;
  vServer: TRALMsQuicServer;
  vPlugin: TRALSelfSignedPlugin;
  vClient: TRALClient;
  vResponse: TRALResponse;
  vLib: string;
begin
  // 2. the native library (msquic.dll beside the program; libmsquic.so.2 on
  //    Linux). RAL_MSQUIC_LIB names the file when it is somewhere else.
  vLib := GetEnvironmentVariable('RAL_MSQUIC_LIB');
  if not QUIC_SUCCEEDED(MsQuicLoad(vLib)) then
  begin
    WriteLn('MsQuic library not found: ', MsQuicLoadError);
    WriteLn('Put msquic.dll (or libmsquic.so.2) beside the program, or set RAL_MSQUIC_LIB.');
    Exit;
  end;
  TRALMsQuicClientHTTP.DefaultLibPath := vLib;

  vDemo := TDemo.Create;
  vServer := TRALMsQuicServer.Create(nil);
  vPlugin := TRALSelfSignedPlugin.Create(vServer);
  vClient := TRALClient.Create(nil);
  vResponse := nil;
  try
    // 3. the server: a port and the certificate the plugin makes on start
    vServer.Port := 8100;
    vServer.LibPath := vLib;
    vPlugin.Folder := StringRAL(IncludeTrailingPathDelimiter({$IFDEF FPC}GetTempDir{$ELSE}TPath.GetTempPath{$ENDIF}) + 'ralquic');
    vPlugin.Server := vServer;
    vServer.CreateRoute('ping', vDemo.Ping);
    vServer.Active := True;
    WriteLn('QUIC server on UDP port ', vServer.Port);

    // 4. the client: the MsQuic engine, and the certificate it trusts (a pin:
    //    the fingerprint of the self-signed certificate, no CA involved)
    vClient.EngineType := ENGINEMSQUIC;
    vClient.BaseURL.Text := 'https://localhost:8100';
    vClient.SSL.Pins.Add(string(vPlugin.Fingerprint));
    vClient.Get('ping', vResponse);
    WriteLn('client got ', vResponse.StatusCode, ' ', vResponse.ResponseText);
  finally
    vResponse.Free;
    vClient.Free;
    vServer.Free;
    vDemo.Free;
  end;
end.
