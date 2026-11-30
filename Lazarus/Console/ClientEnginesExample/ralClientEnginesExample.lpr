program ralClientEnginesExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}
{$IFDEF FPC}{$DEFINE USE_MORMOT2}{$ENDIF}
{$IFDEF RAL_MORMOT2}{$DEFINE USE_MORMOT2}{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALClient, RALResponse,
  // each client engine registers itself when its unit is linked
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALnetHTTPClient,{$ENDIF}
  RALIndyClient,
  {$IFDEF USE_MORMOT2}RALSynopseClient,{$ENDIF}
  RALNgHttp2Client, nghttp2;

// The same request through every client engine this IDE has (TRALClient.EngineType).
// The target is RAL_TARGET_URL; by default the ConsoleApplication sample, which must
// be running on this machine (http://127.0.0.1:8000/teste).
// An engine whose library is missing says so, and the next one runs.
// mORMot2 on Delphi: define RAL_MORMOT2 and put its src folder on the search path.

const
  {$IFDEF FPC}
  Engines: array[0..3] of string = ('fpHTTP', 'Indy', 'mORMot2', 'NgHttp2');
  {$ELSE}
  Engines: array[0..3] of string = ('Indy', 'netHTTP', 'mORMot2', 'NgHttp2');
  {$ENDIF}

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

// splits 'http://host:port/path' into the base URL and the route
procedure SplitURL(const AURL: string; out ABase, ARoute: string);
var
  vPos: Integer;
begin
  vPos := Pos('://', AURL);
  if vPos = 0 then
    vPos := 1
  else
    vPos := vPos + 3;
  while (vPos <= Length(AURL)) and (AURL[vPos] <> '/') do
    Inc(vPos);
  ABase := Copy(AURL, 1, vPos - 1);
  ARoute := Copy(AURL, vPos, MaxInt);
  if ARoute = '' then
    ARoute := '/';
end;

procedure TryEngine(const AName, ABase, ARoute: string);
var
  vClass: TRALClientHTTPClass;
  vClient: TRALClient;
  vResponse: TRALResponse;
begin
  // 1. is the engine in this program?
  vClass := GetEngineClass(StringRAL(AName));
  if vClass = nil then
  begin
    WriteLn(AName, ': not available in this build');
    Exit;
  end;
  // the NgHttp2 engine needs libnghttp2 at run time
  if (AName = 'NgHttp2') and (not NGHTTP2Load) then
  begin
    WriteLn(AName, ': library missing (', NGHTTP2LoadError, ')');
    Exit;
  end;
  vClient := TRALClient.Create(nil);
  try
    // 2. the only line that changes from one engine to the next
    vClient.EngineType := AName;
    vClient.BaseURL.Text := ABase;
    vResponse := nil;
    try
      // 3. the same request
      vClient.Get(StringRAL(ARoute), vResponse);
      WriteLn(AName, ' ', string(vClass.EngineVersion), ': ', vResponse.StatusCode,
        ' HTTP/', string(vResponse.Protocol), ' "', string(vResponse.ResponseText), '"');
    except
      on E: Exception do
        WriteLn(AName, ': failed - ', E.Message);
    end;
    vResponse.Free;
  finally
    vClient.Free;
  end;
end;

var
  vBase, vRoute: string;
  vInt: Integer;
begin
  SplitURL(Env('RAL_TARGET_URL', 'http://127.0.0.1:8000/teste'), vBase, vRoute);
  WriteLn('GET ', vBase, vRoute);
  for vInt := Low(Engines) to High(Engines) do
    TryEngine(Engines[vInt], vBase, vRoute);
end.
