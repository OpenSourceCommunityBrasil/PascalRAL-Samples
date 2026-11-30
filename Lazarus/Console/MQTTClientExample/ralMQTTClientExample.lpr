program ralMQTTClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTClient;

// An MQTT client with PascalRAL (package RALModuleMQTTPackage): connect, subscribe,
// publish and receive. Run MQTTBrokerExample first. The broker comes from RAL_MQTT_URL
// (a whole URL: mqtt://, mqtts://, ws:// or wss://), else from RAL_MQTT_HOST and
// RAL_MQTT_PORT (default mqtt://127.0.0.1:1883).

type
  TDemo = class
  public
    Received: Integer;
    procedure Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
  end;

procedure Say(const AText: string);
begin
  WriteLn(AText);
  Flush(Output);
end;

procedure TDemo.Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
begin
  // runs on the client's thread (a console has no main loop to run it)
  Say('  received on ' + string(AMessage.Topic) + ': ' + string(AMessage.AsString));
  Inc(Received);
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Demo: TDemo;
  Client: TRALMQTTClient;
  I: Integer;
begin
  Demo := TDemo.Create;
  Client := TRALMQTTClient.Create(nil);
  try
    // 1. where the broker is, and who we are
    Client.BrokerURL := StringRAL(Env('RAL_MQTT_URL', 'mqtt://' +
      Env('RAL_MQTT_HOST', '127.0.0.1') + ':' + Env('RAL_MQTT_PORT', '1883')));
    Client.ClientID := 'ral-client-example';
    Client.CleanStart := True;
    Client.SessionStore := mskMemory;
    Client.SynchronizeEvents := False;
    Client.AutoReconnect.Enabled := False;
    // 2. what to do with a message that arrives
    Client.OnMessage := Demo.Arrived;
    // 3. connect: it waits for the broker's answer and raises when there is none
    try
      Client.Connect;
    except
      on E: Exception do
      begin
        Say('No broker answered (' + E.Message + '). Run MQTTBrokerExample first.');
        Exit;
      end;
    end;
    Say('Connected to ' + string(Client.BrokerURL) + ' as ' +
      string(Client.CurrentClientID));
    // 4. subscribe to a filter: casa/# is everything below casa/
    Client.Subscribe('casa/#', mqQoS1);
    // 5. publish: the broker hands each message to who subscribed to it
    Say('Publishing three messages');
    Client.Publish('casa/sala/luz', 'ligada', mqQoS1);
    Client.Publish('casa/cozinha/temperatura', '23.5', mqQoS1);
    Client.Publish('garagem/portao', 'aberto', mqQoS1); // no one subscribed: not received
    I := 0;
    while (Demo.Received < 2) and (I < 3000) do
    begin
      Sleep(10);
      Inc(I, 10);
    end;
    // 6. leave
    Client.Disconnect;
    Say('Disconnected after ' + IntToStr(Demo.Received) + ' messages');
  finally
    Client.Free;
    Demo.Free;
  end;
end.
