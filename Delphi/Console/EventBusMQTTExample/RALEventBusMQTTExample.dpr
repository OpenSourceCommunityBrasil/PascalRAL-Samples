program RALEventBusMQTTExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTClient, RALEventBus, RALEventBusMQTT;

// The event bus of this program, bridged to MQTT: what one instance publishes
// is heard by the other. Run MQTTBrokerExample first, then this program twice:
//   EventBusMQTTExample --name=a      EventBusMQTTExample --name=b
// The broker comes from RAL_MQTT_HOST and RAL_MQTT_PORT (127.0.0.1:1883).

type
  TDemo = class
  public
    Name: string;
    procedure Heard(Sender: TObject; AEvent: TRALEvent);
  end;

procedure TDemo.Heard(Sender: TObject; AEvent: TRALEvent);
begin
  // runs on the thread that delivers the event; flushed to show at once
  WriteLn('[', Name, '] heard ', string(AEvent.Topic), ': ', string(AEvent.Text));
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
  Bus: TRALEventBus;
  Client: TRALMQTTClient;
  Bridge: TRALEventBusMQTT;
begin
  Demo := TDemo.Create;
  Demo.Name := Arg('name', 'a');
  Bus := TRALEventBus.Create(nil);
  Client := TRALMQTTClient.Create(nil);
  Bridge := TRALEventBusMQTT.Create(nil);
  try
    // 1. a MQTT client connected to the broker; it subscribes to what it wants
    //    to receive, with NoLocal so that it does not hear its own messages back
    Client.BrokerURL := StringRAL('mqtt://' + Env('RAL_MQTT_HOST', '127.0.0.1') + ':' +
      Env('RAL_MQTT_PORT', '1883'));
    Client.ClientID := StringRAL('ral-eventbus-' + Demo.Name);
    Client.SynchronizeEvents := False;
    Client.AutoReconnect.Enabled := False;
    Client.Subscriptions.Add('orders/#', mqQoS1).NoLocal := True;

    // 2. the bridge: the bus events of "orders/#" go out, the messages of
    //    "orders/#" that arrive come in as events
    Bridge.Bus := Bus;
    Bridge.Client := Client;
    Bridge.OutFilters.Add('orders/#');
    Bridge.InFilters.Add('orders/#');

    // 3. a subscriber of the bus does not know whether the event is local or not
    Bus.Subscribe('orders/#', Demo.Heard);

    try
      Client.Connect;
    except
      on E: Exception do
      begin
        WriteLn('No broker answered (', E.Message, '). Run MQTTBrokerExample first.');
        Exit;
      end;
    end;
    WriteLn('[', Demo.Name, '] connected, publishing in 3 s');
    Flush(Output);
    Sleep(3000);

    // 4. publishing on the bus is all it takes: the bridge sends it to MQTT
    Bus.Publish('orders/created', RawByteString('order of ' + Demo.Name));
    Sleep(2000);
    Client.Disconnect;
  finally
    Bridge.Free;
    Client.Free;
    Bus.Free;
    Demo.Free;
  end;
end.
