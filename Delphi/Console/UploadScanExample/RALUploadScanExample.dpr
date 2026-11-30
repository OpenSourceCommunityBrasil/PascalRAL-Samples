program RALUploadScanExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALParams, RALInProc, RALUploadScan, RALClamAV;

// An uploaded file may carry a virus. TRALUploadScanPlugin hands every uploaded file
// to a scanner before any route runs; TRALClamAVScanner asks a ClamAV daemon (clamd)
// over TCP. The basics of a server are in ConsoleApplication; here it runs in memory
// (InProc) and the client is the probe.
// Needs a clamd: RAL_CLAMAV_HOST and RAL_CLAMAV_PORT (default 3310); without
// RAL_CLAMAV_HOST it says so and stops.

const
  // the standard antivirus test string (eicar.org): harmless, every scanner flags it
  EICAR = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*';

type
  TApp = class
  public
    procedure Upload(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Upload(ARequest: TRALRequest; AResponse: TRALResponse);
var
  I: Integer;
  vParam: TRALParam;
begin
  // 3. the scan already ran: an infected file never reaches this route
  for I := 0 to ARequest.Params.Count - 1 do
  begin
    vParam := ARequest.Params.Index[I];
    if (vParam.Kind = rpkBODY) and (vParam.FileName <> '') then
      AResponse.Answer(HTTP_OK, 'received ' + vParam.FileName, rctTEXTPLAIN);
  end;
end;

procedure Send(AClient: TRALClient; const AName, AContent: string);
var
  vResp: TRALResponse;
  vData: TStringStream;
begin
  vData := TStringStream.Create(AContent);
  try
    AClient.Request.Clear;
    AClient.Request.AddFile(vData, StringRAL(AName));
    vResp := nil;
    AClient.Post('upload', vResp);
    try
      WriteLn(AName, ' -> ', vResp.StatusCode, ' ', string(vResp.ResponseText));
    finally
      vResp.Free;
    end;
  finally
    vData.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vClam: TRALClamAVScanner;
  vScan: TRALUploadScanPlugin;
  vApp: TApp;
begin
  if GetEnvironmentVariable('RAL_CLAMAV_HOST') = '' then
  begin
    WriteLn('Set RAL_CLAMAV_HOST (and RAL_CLAMAV_PORT) to a ClamAV daemon (clamd with TCPSocket 3310).');
    Exit;
  end;
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vClam := TRALClamAVScanner.Create(nil);
  vScan := TRALUploadScanPlugin.Create(nil);
  vApp := TApp.Create;
  try
    // 1. the scanner: where clamd listens
    vClam.Host := StringRAL(GetEnvironmentVariable('RAL_CLAMAV_HOST'));
    if GetEnvironmentVariable('RAL_CLAMAV_PORT') <> '' then
      vClam.Port := StrToInt(GetEnvironmentVariable('RAL_CLAMAV_PORT'));
    if not vClam.Ping then
    begin
      WriteLn('The clamd at ', string(vClam.Host), ':', vClam.Port, ' did not answer.');
      Exit;
    end;

    // 2. the plugin: every file goes through the scanner; a file that could not be
    //    scanned is refused with 503 (sfaAccept would let it pass)
    vScan.Server := vServer;
    vScan.Scanner := vClam;
    vScan.ScanFailAction := sfaReject;

    vServer.ServerName := 'uploadscan';
    vServer.CreateRoute('upload', vApp.Upload).Allow([amPOST]);
    vServer.Active := True;
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://uploadscan';

    // 4. a clean file goes through; the test string is refused with 422
    Send(vClient, 'notes.txt', 'just some text');
    Send(vClient, 'eicar.txt', EICAR);
  finally
    vApp.Free;
    vScan.Free;
    vClam.Free;
    vClient.Free;
    vServer.Free;
  end;
end.
