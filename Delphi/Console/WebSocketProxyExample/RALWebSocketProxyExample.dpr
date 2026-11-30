program RALWebSocketProxyExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALSocketProxy, RALWebSocket, RALWebSocketClient;

// A WebSocket client that leaves through a proxy (TRALWebSocketClient.Proxy, package
// RALModuleWebSocketPackage): HTTP CONNECT or SOCKS5, with or without a login.
// The proxy comes from RAL_PROXY: http://[user:pass@]host:port or socks5://[user:pass@]host:port.
// Without it the example says what is missing and ends.
// The server is the WebSocketExample (run it first); another one can be named in RAL_WS_URL.

type
  TApp = class
  public
    Echoed: Boolean;
    procedure Arrived(ASender: TRALWebSocketClient; AMessage: TRALWebSocketMessage);
  end;

procedure TApp.Arrived(ASender: TRALWebSocketClient; AMessage: TRALWebSocketMessage);
begin
  WriteLn('received: ', string(AMessage.Text));
  Echoed := True;
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

// reads kind, login, host and port from the RAL_PROXY text
function ReadProxy(const AText: string; AProxy: TRALSocketProxy): Boolean;
var
  vText, vLogin: string;
  vPos: Integer;
begin
  Result := False;
  vText := AText;
  vPos := Pos('://', vText);
  if vPos = 0 then
    Exit;
  if SameText(Copy(vText, 1, vPos - 1), 'http') then
    AProxy.Kind := mpkHTTP
  else if SameText(Copy(vText, 1, vPos - 1), 'socks5') then
    AProxy.Kind := mpkSOCKS5
  else
    Exit;
  Delete(vText, 1, vPos + 2);
  vPos := Pos('@', vText);
  if vPos > 0 then
  begin
    vLogin := Copy(vText, 1, vPos - 1);
    Delete(vText, 1, vPos);
    AProxy.UserName := StringRAL(Copy(vLogin, 1, Pos(':', vLogin + ':') - 1));
    AProxy.Password := StringRAL(Copy(vLogin, Pos(':', vLogin + ':') + 1, MaxInt));
  end;
  vPos := Pos(':', vText);
  if vPos = 0 then
    Exit;
  AProxy.Host := StringRAL(Copy(vText, 1, vPos - 1));
  AProxy.Port := StrToIntDef(Copy(vText, vPos + 1, MaxInt), 0);
  Result := AProxy.Port > 0;
end;

var
  FApp: TApp;
  FClient: TRALWebSocketClient;
  vTries: Integer;
begin
  if Env('RAL_PROXY', '') = '' then
  begin
    WriteLn('RAL_PROXY is not set (http://host:port or socks5://host:port): nothing to do.');
    Exit;
  end;
  FApp := TApp.Create;
  FClient := TRALWebSocketClient.Create(nil);
  try
    // 1. say where the proxy is
    if not ReadProxy(Env('RAL_PROXY', ''), FClient.Proxy) then
    begin
      WriteLn('RAL_PROXY must look like http://host:port or socks5://host:port');
      Exit;
    end;
    // 2. the connection goes to the proxy, which opens the tunnel to the server
    FClient.URL := StringRAL(Env('RAL_WS_URL', 'ws://127.0.0.1:8090/ws/echo'));
    FClient.OnMessage := FApp.Arrived;
    WriteLn('connecting to ', string(FClient.URL), ' through ', Env('RAL_PROXY', ''));
    try
      FClient.Connect;
      WriteLn('connected');
      FClient.Send('hello through the proxy');
      vTries := 0;
      while (not FApp.Echoed) and (vTries < 50) do
      begin
        Sleep(100);
        Inc(vTries);
      end;
      FClient.Disconnect;
    except
      on E: Exception do
        WriteLn('failed: ', E.Message);
    end;
  finally
    FClient.Free;
    FApp.Free;
  end;
end.
