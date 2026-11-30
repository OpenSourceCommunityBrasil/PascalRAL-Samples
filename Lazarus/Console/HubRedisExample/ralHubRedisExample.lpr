program ralHubRedisExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALJson, RALRedisClient, RALWebSocketHubRedis,
  RALWebSocketHub, RALWebSocketHubClient;

// A WebSocket hub whose events cross instances through Redis pub/sub: what one instance
// emits reaches the clients connected to the other. The basics of a server are in
// ConsoleApplication.
// Needs a Redis or Valkey: RAL_REDIS_HOST, RAL_REDIS_PORT (default 6379) and RAL_REDIS_PASSWORD; without
// RAL_REDIS_HOST it says so and stops.
// Run this program twice:
//   HubRedisExample --port=8001      HubRedisExample --port=8002
// Each instance connects one client to its own hub (the probe that prints what
// the hub delivers), waits, and emits one event.

type
  TDemo = class
  public
    Port: string;
    procedure HubEvent(ASender: TRALHubClient; const ATarget: StringRAL; AArgs: TRALJSONArray);
  end;

procedure TDemo.HubEvent(ASender: TRALHubClient; const ATarget: StringRAL; AArgs: TRALJSONArray);
begin
  // runs on the client's reading thread
  if AArgs <> nil then
    WriteLn('[', Port, '] client got ', string(ATarget), ' ', string(AArgs.ToJSON))
  else
    WriteLn('[', Port, '] client got ', string(ATarget));
  Flush(Output);
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

// the value of --key=value in the command line
function Arg(const AKey, ADefault: string): string;
var
  I: Integer;
begin
  Result := ADefault;
  for I := 1 to ParamCount do
    if Pos('--' + AKey + '=', ParamStr(I)) = 1 then
      Result := Copy(ParamStr(I), Length(AKey) + 4, MaxInt);
end;

var
  Demo: TDemo;
  Server: TRALServer;
  Hub: TRALHubModule;
  Redis: TRALRedisClient;
  Backplane: TRALHubRedisBackplane;
  I: Integer;
  Probe: TRALHubClient;
  Port: Integer;
begin
  if Env('RAL_REDIS_HOST', '') = '' then
  begin
    WriteLn('Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or Valkey server.');
    Exit;
  end;
  Demo := TDemo.Create;
  Demo.Port := Arg('port', '8001');
  Port := StrToInt(Demo.Port);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Hub := TRALHubModule.Create(nil);
  Redis := TRALRedisClient.Create(nil);
  Backplane := TRALHubRedisBackplane.Create(nil);
  Probe := TRALHubClient.Create(nil);
  try
    // 1. the hub: a WebSocket route the clients connect to
    Hub.Server := Server;
    Hub.Path := '/hub';

    // 2. the backplane: the events travel on one Redis channel (ChannelPrefix +
    //    Channel); it subscribes when the server starts
    Redis.Host := StringRAL(Env('RAL_REDIS_HOST', ''));
    Redis.Port := StrToInt(Env('RAL_REDIS_PORT', '6379'));
    Redis.Password := StringRAL(Env('RAL_REDIS_PASSWORD', ''));
    Backplane.Client := Redis;
    Backplane.Channel := 'demo';
    Backplane.Hub := Hub;

    Server.Port := Port;
    try
      Server.Active := True;
    except
      on E: Exception do
      begin
        WriteLn('Could not start (', E.Message, ').');
        Exit;
      end;
    end;
    // the events of the others arrive from the moment the subscription is confirmed
    I := 0;
    while (not Backplane.Subscribed) and (I < 50) do
    begin
      Sleep(100);
      Inc(I);
    end;
    if not Backplane.Subscribed then
    begin
      WriteLn('The Redis did not answer (RAL_REDIS_HOST/PORT/PASSWORD).');
      Exit;
    end;

    // 3. the probe: a client of this instance's own hub
    Probe.URL := StringRAL('ws://127.0.0.1:' + IntToStr(Port) + '/hub');
    Probe.OnHubEvent := Demo.HubEvent;
    Probe.Connect;
    WriteLn('[', Port, '] hub on ws://127.0.0.1:', Port, '/hub, emitting in 3 s');
    Flush(Output);
    Sleep(3000);

    // 4. an event of the hub goes to its clients and, through the backplane,
    //    to the clients of the other instances
    Hub.Emit('Chat.Message', '["hello from ' + IntToStr(Port) + '"]');
    Sleep(2000);
    Probe.Disconnect;
    Server.Active := False;
  finally
    Probe.Free;
    Backplane.Free;
    Redis.Free;
    Hub.Free;
    Server.Free;
    Demo.Free;
  end;
end.
