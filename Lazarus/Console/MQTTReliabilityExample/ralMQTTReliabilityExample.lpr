program ralMQTTReliabilityExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTClient;

// What each QoS promises, with PascalRAL (package RALModuleMQTTPackage): a retained
// message, QoS 1 and 2, a session that outlives the connection and a last will.
// Run MQTTBrokerExample first (RAL_MQTT_HOST and RAL_MQTT_PORT, default 127.0.0.1:1883).
// The basics of a client are in MQTTClientExample.

type
  TDemo = class
  public
    Count: Integer;
    procedure Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
    procedure Wait(ATotal: Integer);
  end;

procedure Say(const AText: string);
begin
  WriteLn(AText);
  Flush(Output);
end;

procedure TDemo.Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
var
  vText: string;
begin
  vText := '  ' + string(TRALMQTTClient(Sender).ClientID) + ' received ' +
    string(AMessage.Topic) + ' = ' + string(AMessage.AsString);
  if AMessage.Retain then
    vText := vText + ' (retained)';
  Say(vText);
  Inc(Count);
end;

procedure TDemo.Wait(ATotal: Integer);
var
  I: Integer;
begin
  I := 0;
  while (Count < ATotal) and (I < 3000) do
  begin
    Sleep(10);
    Inc(I, 10);
  end;
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

function NewClient(ADemo: TDemo; const AID: string): TRALMQTTClient;
begin
  Result := TRALMQTTClient.Create(nil);
  Result.BrokerURL := StringRAL('mqtt://' + Env('RAL_MQTT_HOST', '127.0.0.1') + ':' +
    Env('RAL_MQTT_PORT', '1883'));
  Result.ClientID := StringRAL(AID);
  Result.SessionStore := mskMemory;
  Result.SynchronizeEvents := False;
  Result.AutoReconnect.Enabled := False;
  Result.OnMessage := ADemo.Arrived;
end;

var
  Demo: TDemo;
  Pub, Sub, Sensor: TRALMQTTClient;
begin
  Demo := TDemo.Create;
  Pub := NewClient(Demo, 'ral-publisher');
  Sub := NewClient(Demo, 'ral-subscriber');
  Sensor := NewClient(Demo, 'ral-sensor');
  try
    // the subscriber keeps its session: CleanStart False and a SessionExpiry
    Sub.CleanStart := False;
    Sub.SessionExpiry := 300;
    Sub.Subscriptions.Add('estado/#', mqQoS1);
    Sub.Subscriptions.Add('fila/#', mqQoS1);
    Sub.Subscriptions.Add('status/#', mqQoS1);
    // the sensor's last will: the broker publishes it when the sensor is lost
    Sensor.Will.Enabled := True;
    Sensor.Will.Topic := 'status/sensor';
    Sensor.Will.Payload := 'offline';
    Sensor.Will.QoS := mqQoS1;
    try
      Pub.Connect;
    except
      on E: Exception do
      begin
        Say('No broker answered (' + E.Message + '). Run MQTTBrokerExample first.');
        Exit;
      end;
    end;
    // 1. retained: the broker keeps the last one of a topic for who subscribes later
    Say('1. Retained message: published before anyone subscribes');
    Pub.PublishWait('estado/porta', RALMQTTBytes('aberta'), mqQoS1, True);
    Sub.Connect;
    Demo.Wait(1);
    // 2. QoS 1 and 2: PublishWait waits for the end of the flow
    Say('2. QoS 1 and 2: PublishWait returns when the flow ends, and 0 is success');
    Say('  QoS 1 (PUBACK), code ' + IntToStr(Pub.PublishWait('medidas/a',
      RALMQTTBytes('21'), mqQoS1)));
    Say('  QoS 2 (PUBREC, PUBREL, PUBCOMP), code ' + IntToStr(Pub.PublishWait('medidas/b',
      RALMQTTBytes('22'), mqQoS2)));
    // 3. the broker keeps the session (and its queue) for a client that left
    Say('3. Persistent session: the subscriber is away while two messages are published');
    Sub.Disconnect;
    Pub.PublishWait('fila/1', RALMQTTBytes('primeira'), mqQoS1);
    Pub.PublishWait('fila/2', RALMQTTBytes('segunda'), mqQoS1);
    Sub.Connect;
    Demo.Wait(3);
    Say('  session present: ' + BoolToStr(Sub.ServerInfo.SessionPresent, True));
    // 4. Disconnect with reason $04 makes the broker publish the will
    Say('4. Last will: the sensor disconnects with reason 4 (the will is published)');
    Sensor.Connect;
    Sensor.Disconnect($04);
    Demo.Wait(4);
    Pub.Publish('estado/porta', '', mqQoS1, True); // an empty retained message clears it
    Sub.Disconnect;
    Pub.Disconnect;
  finally
    Sensor.Free;
    Sub.Free;
    Pub.Free;
    Demo.Free;
  end;
end.
