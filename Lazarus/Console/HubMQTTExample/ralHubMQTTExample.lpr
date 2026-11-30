program ralHubMQTTExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALJson, RALMQTTClient, RALWebSocketHubMQTT,
  RALWebSocketHub, RALWebSocketHubClient;

// A WebSocket hub whose events cross instances through MQTT: what one instance
// emits reaches the clients connected to the other. The basics of a server are in
// ConsoleApplication.
// Run MQTTBrokerExample first (RAL_MQTT_HOST and RAL_MQTT_PORT, default 127.0.0.1:1883).
// Run this program twice:
//   HubMQTTExample --port=8001      HubMQTTExample --port=8002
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
  MQTT: TRALMQTTClient;
  Backplane: TRALHubMQTTBackplane;
  Probe: TRALHubClient;
  Port: Integer;
begin
  Demo := TDemo.Create;
  Demo.Port := Arg('port', '8001');
  Port := StrToInt(Demo.Port);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Hub := TRALHubModule.Create(nil);
  MQTT := TRALMQTTClient.Create(nil);
  Backplane := TRALHubMQTTBackplane.Create(nil);
  Probe := TRALHubClient.Create(nil);
  try
    // 1. the hub: a WebSocket route the clients connect to
    Hub.Server := Server;
    Hub.Path := '/hub';

    // 2. the backplane: an MQTT client (the broker) carries the events on the
    //    topic ralhub/<Channel>; it connects when the server starts
    MQTT.BrokerURL := StringRAL('mqtt://' + Env('RAL_MQTT_HOST', '127.0.0.1') + ':' +
      Env('RAL_MQTT_PORT', '1883'));
    MQTT.ClientID := StringRAL('ral-hub-' + Demo.Port);
    MQTT.SynchronizeEvents := False;
    MQTT.AutoReconnect.Enabled := False;
    Backplane.Client := MQTT;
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
    Sleep(500);
    if not MQTT.Active then
    begin
      WriteLn('No broker answered. Run MQTTBrokerExample first.');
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
    MQTT.Free;
    Hub.Free;
    Server.Free;
    Demo.Free;
  end;
end.
