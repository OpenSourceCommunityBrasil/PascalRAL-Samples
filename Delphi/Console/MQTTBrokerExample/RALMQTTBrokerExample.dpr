program RALMQTTBrokerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTBroker;

// An MQTT broker (3.1.1 and 5.0) with PascalRAL (package RALModuleMQTTPackage).
// It listens on port 1883, or on RAL_MQTT_PORT. The MQTT clients of the other
// examples (MQTTClientExample...) connect to it. Stop it with Ctrl+C.

procedure Say(const AText: string);
begin
  // flushed, so a pipe or a log file shows each line at once
  WriteLn(AText);
  Flush(Output);
end;

type
  TDemo = class
  public
    procedure Connected(Sender: TObject; AClient: TRALMQTTBrokerClient;
      var AReasonCode: Byte);
    procedure Arrived(Sender: TObject; AMessage: TRALMQTTBrokerMessage);
  end;

procedure TDemo.Connected(Sender: TObject; AClient: TRALMQTTBrokerClient;
  var AReasonCode: Byte);
begin
  // the broker asks before accepting: AReasonCode 0 lets the client in
  if AClient.Version = mv50 then
    Say('client connected: ' + string(AClient.ClientID) + ' (MQTT 5.0)')
  else
    Say('client connected: ' + string(AClient.ClientID) + ' (MQTT 3.1.1)');
end;

procedure TDemo.Arrived(Sender: TObject; AMessage: TRALMQTTBrokerMessage);
begin
  // every message the broker routes, only to look at (a poll thread calls it)
  Say('message on ' + string(AMessage.Topic) + ': ' + string(AMessage.AsString));
end;

var
  Demo: TDemo;
  Broker: TRALMQTTBroker;
  Port: string;
begin
  Demo := TDemo.Create;
  Broker := TRALMQTTBroker.Create(nil);
  try
    // 1. the broker is a component: Port is the MQTT port
    Port := GetEnvironmentVariable('RAL_MQTT_PORT');
    if Port <> '' then
      Broker.Port := StrToInt(Port)
    else
      Broker.Port := RALMQTTPort;
    // 2. who may come in: anonymous clients are refused by default, as in
    // Mosquitto 2; here everybody may, which is for tests only (see MQTTAuthExample)
    Broker.AllowAnonymous := True;
    Broker.SessionStore := mskMemory;
    // 3. events: who connects and what is published
    Broker.OnConnect := Demo.Connected;
    Broker.OnMessage := Demo.Arrived;
    // 4. start it
    Broker.Active := True;
    Say('MQTT broker listening on port ' + IntToStr(Broker.Port) + '. Ctrl+C stops it.');
    while True do
      Sleep(200);
  finally
    Broker.Free;
    Demo.Free;
  end;
end.
