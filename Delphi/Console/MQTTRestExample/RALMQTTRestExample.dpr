program RALMQTTRestExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALParams, RALServer, RALInProc, RALClient, RALResponse,
  RALMQTTTypes, RALMQTTBroker, RALMQTTClient, RALMQTTRestModule;

// Publishing to MQTT by HTTP with PascalRAL (RALModuleMQTTPackage): TRALMQTTRestModule
// adds routes to a RAL server that reach a broker. The basics of a server are in
// ConsoleApplication; here the server is in memory (InProc) and the program calls it
// itself, only to show the routes: with Indy or fpHTTP, any HTTP client does the same.
// The broker listens on 1883 (or RAL_MQTT_PORT), so MQTTClientExample can subscribe to it.

procedure Say(const AText: string);
begin
  WriteLn(AText);
  Flush(Output);
end;

type
  TDemo = class
  public
    procedure Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
  end;

procedure TDemo.Arrived(Sender: TObject; AMessage: TRALMQTTMessage);
begin
  Say('  MQTT subscriber received ' + string(AMessage.Topic) + ' = ' +
    string(AMessage.AsString));
end;

var
  Demo: TDemo;
  Broker: TRALMQTTBroker;
  Server: TRALInProcServer;
  Module: TRALMQTTRestModule;
  Http: TRALClient;
  Subscriber: TRALMQTTClient;
  Response: TRALResponse;
  Port: string;
begin
  Demo := TDemo.Create;
  Broker := TRALMQTTBroker.Create(nil);
  Server := TRALInProcServer.Create(nil);
  Module := TRALMQTTRestModule.Create(nil);
  Http := TRALClient.Create(nil);
  Subscriber := TRALMQTTClient.Create(nil);
  try
    // 1. the broker the routes reach (the server's plugins and authentication
    // would apply to the routes too: see MQTTAuthExample)
    Port := GetEnvironmentVariable('RAL_MQTT_PORT');
    if Port = '' then
      Port := '1883';
    Broker.Port := StrToInt(Port);
    Broker.AllowAnonymous := True;
    Broker.SessionStore := mskMemory;
    Broker.Active := True;
    // 2. the module: its routes begin at Domain, on this server
    Server.ServerName := 'mqtt';
    Module.Domain := '/mqtt';
    Module.Server := Server;
    Module.Broker := Broker;
    Server.Active := True;
    // a plain MQTT subscriber, to see what the HTTP call becomes
    Subscriber.BrokerURL := StringRAL('mqtt://127.0.0.1:' + Port);
    Subscriber.ClientID := 'ral-rest-subscriber';
    Subscriber.CleanStart := True;
    Subscriber.SessionStore := mskMemory;
    Subscriber.SynchronizeEvents := False;
    Subscriber.OnMessage := Demo.Arrived;
    Subscriber.Connect;
    Subscriber.Subscribe('casa/#', mqQoS1);
    // 3. POST /mqtt/publish/<topic>: the body is the payload; qos and retain by query
    Http.EngineType := 'InProc';
    Http.BaseURL.Text := 'inproc://mqtt';
    Http.Request.Params.AddParam('ral_body', 'ligada', rpkBODY);
    Response := nil;
    Http.Post('/mqtt/publish/casa/sala/luz?qos=1&retain=true', Response);
    try
      Say('POST /mqtt/publish/casa/sala/luz -> ' + IntToStr(Response.StatusCode));
    finally
      FreeAndNil(Response);
    end;
    Sleep(300);
    // 4. GET /mqtt/retained/<topic>: the retained message, or 404
    Http.Get('/mqtt/retained/casa/sala/luz', Response);
    try
      Say('GET  /mqtt/retained/casa/sala/luz -> ' + IntToStr(Response.StatusCode) + ' ' +
        string(Response.ResponseText));
    finally
      FreeAndNil(Response);
    end;
    Http.Get('/mqtt/clients', Response);
    try
      Say('GET  /mqtt/clients -> ' + IntToStr(Response.StatusCode) + ' ' +
        string(Response.ResponseText));
    finally
      FreeAndNil(Response);
    end;
    Broker.ClearRetained('casa/sala/luz');
    Subscriber.Disconnect;
  finally
    Subscriber.Free;
    Http.Free;
    Module.Free;
    Server.Free;
    Broker.Free;
    Demo.Free;
  end;
end.
