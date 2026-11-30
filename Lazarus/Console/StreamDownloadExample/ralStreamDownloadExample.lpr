program ralStreamDownloadExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALRequest, RALResponse, RALClient, RALParams,
  RALSHA2_32,
  {$IFDEF FPC}
  RALfpHTTPServer, RALfpHTTPClient;
  {$ELSE}
  RALIndyServer, RALIndyClient;
  {$ENDIF}

// A big answer sent in pieces (Send) and read in pieces (OnReceiveData): neither side
// holds the whole body. The server sends the SHA-256 of what it will send in a header
// and the client checks the one it computed while the pieces arrived.
// The basics of a server are in ConsoleApplication; the engine must send live
// (Indy, fpHTTP, Sagui, Synopse smThreads), see the wiki page resposta-em-fluxo.

const
  PieceSize = 65536;
  PieceCount = 16;

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  TDemo = class
  public
    Hash: TRALSHA2_32;
    Pieces: Integer;
    Bytes: Int64;
    procedure Download(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Arrived(ASender: TObject; AResponse: TRALResponse; const ABuffer;
      ASize: IntegerRAL; var ACancel: boolean);
  end;

// the content is made on the fly: piece AIndex is the same every time
procedure FillPiece(AIndex: Integer; var ABuffer: TBytes);
var
  I: Integer;
begin
  SetLength(ABuffer, PieceSize);
  for I := 0 to PieceSize - 1 do
    ABuffer[I] := Byte(AIndex * 31 + I * 7 + (I shr 8));
end;

function HexOf(const ADigest: TBytes): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(ADigest) do
    Result := Result + LowerCase(IntToHex(ADigest[I], 2));
end;

procedure TDemo.Download(ARequest: TRALRequest; AResponse: TRALResponse);
var
  Sum: TRALSHA2_32;
  Buffer: TBytes;
  I: Integer;
begin
  Sum := TRALSHA2_32.Create;
  try
    Sum.HashBegin;
    for I := 1 to PieceCount do
    begin
      FillPiece(I, Buffer);
      Sum.HashUpdate(@Buffer[0], PieceSize);
    end;
    // the headers go out with the first Send: set them before it
    AResponse.ContentType := rctAPPLICATIONOCTETSTREAM;
    AResponse.AddHeader('X-Sha256', StringRAL(HexOf(Sum.HashEnd)));
  finally
    Sum.Free;
  end;
  // 1. Send gives one piece to the wire now; False means the client went away
  for I := 1 to PieceCount do
  begin
    FillPiece(I, Buffer);
    if not AResponse.Send(Buffer[0], PieceSize) then
      Exit;
  end;
end;

procedure TDemo.Arrived(ASender: TObject; AResponse: TRALResponse; const ABuffer;
  ASize: IntegerRAL; var ACancel: boolean);
begin
  // 2. a piece, already decoded; the thread of the call: count it, hash it, let it go
  Inc(Pieces);
  Inc(Bytes, ASize);
  Hash.HashUpdate(@ABuffer, ASize);
end;

var
  Demo: TDemo;
  Server: TServer;
  Client: TRALClient;
  Response: TRALResponse;
  Expected, Got: string;
  Param: TRALParam;
begin
  Demo := TDemo.Create;
  Server := TServer.Create(nil);
  Client := TRALClient.Create(nil);
  Demo.Hash := TRALSHA2_32.Create;
  try
    // the route is marked Streaming: Sagui runs it on a thread of its own
    Server.Port := 0; // any free port, BoundPort says which
    Server.CreateRoute('download', Demo.Download).Streaming := True;
    Server.Active := True;
    Client.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    Client.BaseURL.Text := 'http://127.0.0.1:' + IntToStr(Server.BoundPort);

    // 3. the call hands each piece to the handler instead of keeping the body
    Demo.Hash.HashBegin;
    Response := nil;
    Client.Get('download', Demo.Arrived, Response);
    try
      Got := HexOf(Demo.Hash.HashEnd);
      Param := Response.Params.GetKind['X-Sha256', rpkHEADER];
      if Param <> nil then
        Expected := string(Param.AsString);
      WriteLn('status ', Response.StatusCode, ', ', Demo.Bytes, ' bytes in ', Demo.Pieces, ' pieces');
      WriteLn('sha256 sent:     ', Expected);
      WriteLn('sha256 received: ', Got);
      // 4. the same hash: nothing lost or reordered on the way
      if Got = Expected then
        WriteLn('the download is intact')
      else
        WriteLn('the download is DIFFERENT');
    finally
      Response.Free;
    end;
  finally
    Demo.Hash.Free;
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
