program ralRedisPubSubExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALTypes, RALRedisClient, RALRedisSubscriber;

// Pub/sub with PascalRAL (package RALStoreRedisPackage): whoever publishes to a channel
// reaches everyone subscribed to it, at that moment (Redis keeps nothing for those who
// are not listening). TRALRedisSubscriber listens on a connection and a thread of its
// own, since a subscribed connection takes no other command. The server comes from
// RAL_REDIS_HOST, RAL_REDIS_PORT (default 6379) and RAL_REDIS_PASSWORD (default none).
// Without RAL_REDIS_HOST the program says what is missing and ends.

type
  TDemo = class
  public
    Lock: TCriticalSection;
    Messages: TStringList;
    constructor Create;
    destructor Destroy; override;
    procedure Arrived(Sender: TObject; const AChannel, APattern: StringRAL;
      const APayload: RawByteString);
  end;

constructor TDemo.Create;
begin
  Lock := TCriticalSection.Create;
  Messages := TStringList.Create;
end;

destructor TDemo.Destroy;
begin
  Messages.Free;
  Lock.Free;
  inherited Destroy;
end;

procedure TDemo.Arrived(Sender: TObject; const AChannel, APattern: StringRAL;
  const APayload: RawByteString);
begin
  // the subscriber's own thread: keep it short and thread safe (the main thread prints)
  Lock.Acquire;
  try
    Messages.Add('received on ' + string(AChannel) + ': ' + string(APayload));
  finally
    Lock.Release;
  end;
end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Demo: TDemo;
  Redis: TRALRedisClient;
  Subscriber: TRALRedisSubscriber;
  I: Integer;
begin
  if Env('RAL_REDIS_HOST', '') = '' then
  begin
    WriteLn('Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or ' +
      'Valkey server. Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Redis := TRALRedisClient.Create(nil);
  Subscriber := TRALRedisSubscriber.Create(nil);
  try
    // 1. the client: the server's address and password
    Redis.Host := StringRAL(Env('RAL_REDIS_HOST', ''));
    Redis.Port := StrToInt(Env('RAL_REDIS_PORT', '6379'));
    Redis.Password := StringRAL(Env('RAL_REDIS_PASSWORD', ''));
    try
      Redis.Ping;
    except
      on E: Exception do
      begin
        WriteLn('Redis did not answer: ', E.Message);
        Exit;
      end;
    end;
    WriteLn('Connected to ', Redis.Host, ':', Redis.Port);

    // 2. the subscriber: the channels and what to do with each message
    Subscriber.Client := Redis;
    Subscriber.Channels.Add('demo:news');
    Subscriber.OnMessage := Demo.Arrived;
    Subscriber.Active := True;
    // 3. wait until Redis confirms the subscription: what is published before is lost
    if not Subscriber.WaitSubscribed(1, 3000) then
    begin
      WriteLn('The subscription was not confirmed.');
      Exit;
    end;
    // 4. publish (from any connection): every subscriber hears it
    for I := 1 to 3 do
      Redis.Publish('demo:news', RawByteString('news number ' + IntToStr(I)));
    I := 0;
    while (Demo.Messages.Count < 3) and (I < 3000) do
    begin
      Sleep(10);
      Inc(I, 10);
    end;
    Demo.Lock.Acquire;
    try
      for I := 0 to Demo.Messages.Count - 1 do
        WriteLn(Demo.Messages[I]);
    finally
      Demo.Lock.Release;
    end;
    Subscriber.Active := False;
  finally
    Subscriber.Free;
    Redis.Free;
    Demo.Free;
  end;
end.
