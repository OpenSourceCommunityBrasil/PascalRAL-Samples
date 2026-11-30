program RALMQTTAuthExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMQTTTypes, RALMQTTAuth, RALMQTTBroker, RALMQTTClient;

// Who may connect to an MQTT broker, with PascalRAL (package RALModuleMQTTPackage):
// a broker with one user, and three clients: one with the user's password (Basic),
// one with SCRAM-SHA-256 (MQTT 5.0, the password never travels) and one with a
// wrong password, which is refused. The broker runs in this program, on port 1885
// (or RAL_MQTT_PORT) so that it does not meet MQTTBrokerExample on 1883.

procedure Say(const AText: string);
begin
  WriteLn(AText);
  Flush(Output);
end;

procedure TryToConnect(AClient: TRALMQTTClient; APort: Integer; const AWhat: string);
begin
  AClient.BrokerURL := StringRAL('mqtt://127.0.0.1:' + IntToStr(APort));
  AClient.SessionStore := mskMemory;
  AClient.SynchronizeEvents := False;
  AClient.AutoReconnect.Enabled := False;
  try
    AClient.Connect;
    Say(AWhat + ': accepted');
    AClient.Disconnect;
  except
    on E: Exception do
      Say(AWhat + ': refused (' + E.Message + ')');
  end;
end;

var
  Broker: TRALMQTTBroker;
  Client: TRALMQTTClient;
  Basic: TRALMQTTBasicAuth;
  SCRAM: TRALMQTTSCRAMAuth;
begin
  Broker := TRALMQTTBroker.Create(nil);
  Client := TRALMQTTClient.Create(nil);
  Basic := TRALMQTTBasicAuth.Create(nil);
  SCRAM := TRALMQTTSCRAMAuth.Create(nil);
  try
    // 1. the broker: nobody enters unless listed (AllowAnonymous is False)
    Broker.Port := 1885;
    if GetEnvironmentVariable('RAL_MQTT_PORT') <> '' then
      Broker.Port := StrToInt(GetEnvironmentVariable('RAL_MQTT_PORT'));
    Broker.SessionStore := mskMemory;
    Broker.Users.Add('ana=segredo');
    Broker.AuthMethods.Add('SCRAM-SHA-256'); // the same user, for MQTT 5.0 enhanced login
    Broker.Active := True;
    Say('Broker with one user on port ' + IntToStr(Broker.Port));
    // 2. user name and password in the CONNECT
    Basic.UserName := 'ana';
    Basic.Password := 'segredo';
    Client.Authentication := Basic;
    Client.ClientID := 'ral-basic';
    TryToConnect(Client, Broker.Port, '  Basic with the right password');
    // 3. SCRAM: the client proves it knows the password without sending it
    SCRAM.UserName := 'ana';
    SCRAM.Password := 'segredo';
    Client.Authentication := SCRAM;
    Client.ClientID := 'ral-scram';
    TryToConnect(Client, Broker.Port, '  SCRAM-SHA-256');
    // 4. a wrong password is refused with a reason code
    Basic.Password := 'errada';
    Client.Authentication := Basic;
    Client.ClientID := 'ral-wrong';
    TryToConnect(Client, Broker.Port, '  Basic with a wrong password');
    Client.Authentication := nil;
    Broker.Active := False;
  finally
    SCRAM.Free;
    Basic.Free;
    Client.Free;
    Broker.Free;
  end;
end.
