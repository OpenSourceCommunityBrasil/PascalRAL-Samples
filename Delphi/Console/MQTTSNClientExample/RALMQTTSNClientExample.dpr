program RALMQTTSNClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTSNTypes, RALMQTTClient, RALMQTTSNClient;

// An MQTT-SN device with PascalRAL (package RALModuleMQTTPackage): it registers a topic,
// subscribes and publishes over UDP, through the gateway of MQTTSNGatewayExample (run
// that first). The gateway comes from RAL_MQTTSN_HOST and RAL_MQTTSN_PORT (default
// 127.0.0.1:1884).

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
  Device: TRALMQTTSNClient;
  I: Integer;
begin
  Demo := TDemo.Create;
  Device := TRALMQTTSNClient.Create(nil);
  try
    // 1. the gateway's address (a UDP port), and the version of the protocol
    Device.Host := StringRAL(Env('RAL_MQTTSN_HOST', '127.0.0.1'));
    Device.Port := StrToInt(Env('RAL_MQTTSN_PORT', '1884'));
    Device.SNVersion := sv12;
    Device.ClientID := 'ral-sn-device';
    Device.CleanStart := True;
    Device.SynchronizeEvents := False;
    Device.OnMessage := Demo.Arrived;
    // 2. connect: one request at a time, each resent until the gateway answers
    try
      Device.Connect;
    except
      on E: Exception do
      begin
        Say('No gateway answered (' + E.Message + '). Run MQTTSNGatewayExample first.');
        Exit;
      end;
    end;
    Say('Connected to the gateway ' + string(Device.Host) + ':' + IntToStr(Device.Port));
    // 3. the topic name travels once: the gateway answers with a number (topic id)
    Say('Topic id of casa/sensor/1: ' + IntToStr(Device.RegisterTopic('casa/sensor/1')));
    // 4. subscribe and publish
    Device.Subscribe('casa/#', mqQoS1);
    Device.Publish('casa/sensor/1', '23.5', mqQoS1);
    I := 0;
    while (Demo.Received < 1) and (I < 3000) do
    begin
      Sleep(10);
      Inc(I, 10);
    end;
    Device.Disconnect;
    Say('Disconnected');
  finally
    Device.Free;
    Demo.Free;
  end;
end.
