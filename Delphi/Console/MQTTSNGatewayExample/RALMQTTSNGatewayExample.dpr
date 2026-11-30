program RALMQTTSNGatewayExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTSNTypes, RALMQTTBroker, RALMQTTSNGateway;

// An MQTT-SN gateway with PascalRAL (package RALModuleMQTTPackage): devices that speak
// MQTT-SN over UDP (1.2 and 2.0 side by side) become clients of the broker in front of
// it. The broker listens on 1883 (or RAL_MQTT_PORT), the gateway on UDP 1884, so run it
// instead of MQTTBrokerExample. MQTTSNClientExample is the device. Stop with Ctrl+C.

procedure Say(const AText: string);
begin
  WriteLn(AText);
  Flush(Output);
end;

type
  TDemo = class
  public
    procedure Arrived(Sender: TObject; AMessage: TRALMQTTBrokerMessage);
  end;

procedure TDemo.Arrived(Sender: TObject; AMessage: TRALMQTTBrokerMessage);
begin
  Say('message on ' + string(AMessage.Topic) + ': ' + string(AMessage.AsString));
end;

var
  Demo: TDemo;
  Broker: TRALMQTTBroker;
  Gateway: TRALMQTTSNGateway;
  Port: string;
begin
  Demo := TDemo.Create;
  Broker := TRALMQTTBroker.Create(nil);
  Gateway := TRALMQTTSNGateway.Create(nil);
  try
    // 1. the broker the devices will reach (the basics are in MQTTBrokerExample);
    // OnMessage shows what the devices publish
    Port := GetEnvironmentVariable('RAL_MQTT_PORT');
    if Port <> '' then
      Broker.Port := StrToInt(Port);
    Broker.AllowAnonymous := True;
    Broker.SessionStore := mskMemory;
    Broker.OnMessage := Demo.Arrived;
    // 2. the gateway: linked to the broker, it starts and stops with it
    Gateway.Broker := Broker;
    Gateway.Port := RALMQTTSNPort;
    Gateway.Versions := [sv12, sv20];
    // 3. topics both sides know by number, so a device can publish without registering
    Gateway.PredefinedTopics.Add('7=casa/porta');
    Broker.Active := True;
    Say('MQTT broker on port ' + IntToStr(Broker.Port) + ', MQTT-SN gateway on UDP port ' +
      IntToStr(Gateway.Port) + '. Ctrl+C stops it.');
    while True do
      Sleep(200);
  finally
    Gateway.Free;
    Broker.Free;
    Demo.Free;
  end;
end.
