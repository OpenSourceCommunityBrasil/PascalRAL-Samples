program ralCompressionExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALContent, RALCompress, RALCompressBrotli, RALCompressZStd,
  brotlilib, ZSTDLib;

// The client asks for a compression and the server answers in it: gzip, deflate,
// Brotli and Zstandard (packages RALCompressBrotliPackage and RALCompressZStdPackage,
// which need their submodules in src/others and the brotli and zstd libraries).
// The basics of a server are in ConsoleApplication; here it runs in memory (InProc).

const
  Codings: array[0..3] of string = ('gzip', 'deflate', 'br', 'zstd');

type
  TDemo = class
    Sent: Int64RAL;
    procedure Finished(ARequest: TRALRequest);
    procedure Text(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Finished(ARequest: TRALRequest);
begin
  // the server is done with the request: BytesSent is what went on the wire
  Sent := ARequest.BytesSent;
end;

procedure TDemo.Text(ARequest: TRALRequest; AResponse: TRALResponse);
var
  I: Integer;
  S: StringRAL;
begin
  ARequest.AddFinishHandler(Finished);
  S := '';
  for I := 1 to 400 do
    S := S + 'Line ' + StringRAL(IntToStr(I)) + ': PascalRAL compresses what the client asks.'#10;
  AResponse.Answer(HTTP_OK, S, rctTEXTPLAIN);
end;

var
  Demo: TDemo;
  Server: TRALInProcServer;
  Compress: TRALCompressPlugin;
  Client: TRALClient;
  Response: TRALResponse;
  I: Integer;
  Missing: string;
begin
  Demo := TDemo.Create;
  Server := TRALInProcServer.Create(nil);
  Compress := TRALCompressPlugin.Create(nil);
  Client := TRALClient.Create(nil);
  try
    // 1. the server only links the compression plugin: ctNone follows the client
    Compress.Server := Server;
    Server.ServerName := 'compression';
    Server.CreateRoute('text', Demo.Text);
    Server.Active := True;
    Client.EngineType := 'InProc';
    Client.BaseURL.Text := 'inproc://compression';

    // 2. Brotli and Zstandard load their libraries at start: say which one is missing
    Missing := '';
    if not TBrotli.IsLoaded then
      Missing := Missing + ' brotli';
    if not ZSTDIsLoaded then
      Missing := Missing + ' zstd';
    if Missing <> '' then
      WriteLn('Library not found:', Missing, ' (see the README); going on with the others');

    for I := Low(Codings) to High(Codings) do
    begin
      if ((Codings[I] = 'br') and not TBrotli.IsLoaded) or
         ((Codings[I] = 'zstd') and not ZSTDIsLoaded) then
        Continue;
      // 3. the client asks one coding in Accept-Encoding
      Client.AcceptEncoding := StringRAL(Codings[I]);
      Response := nil;
      Client.Get('text', Response);
      try
        WriteLn(Format('%-8s status %d, Content-Encoding "%s", %d bytes on the wire, %d after reading',
          [Codings[I], Response.StatusCode, string(Response.ContentEncoding), Demo.Sent,
           Response.ResponseStream.Size]));
      finally
        Response.Free;
      end;
    end;
  finally
    Client.Free;
    Compress.Free;
    Server.Free;
    Demo.Free;
  end;
end.
