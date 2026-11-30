program ralRedisExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, Contnrs,
  RALTypes, RALRedisClient;

// Redis and Valkey commands with PascalRAL (package RALStoreRedisPackage): strings with
// expiry, counters, hashes, and a pipeline of 1000 commands in one round trip.
// The server comes from RAL_REDIS_HOST, RAL_REDIS_PORT (default 6379) and
// RAL_REDIS_PASSWORD (default none). Without RAL_REDIS_HOST the program says what is
// missing and ends. Store and pub/sub have their own examples (RedisStoreExample,
// RedisPubSubExample).

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Redis: TRALRedisClient;
  Pipe: TRALRedisPipeline;
  Replies: TObjectList;
  Value: RawByteString;
  Fields: TStringList;
  Start: TDateTime;
  I: Integer;
begin
  if Env('RAL_REDIS_HOST', '') = '' then
  begin
    WriteLn('Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or ' +
      'Valkey server. Nothing was connected.');
    Exit;
  end;
  Redis := TRALRedisClient.Create(nil);
  Fields := TStringList.Create;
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

    // 2. commands: a string that expires (the time is in milliseconds), a counter, a hash
    WriteLn('Commands');
    Redis.SetValue('demo:greeting', 'hello', 60000);
    if Redis.GetValue('demo:greeting', Value) then
      WriteLn('  demo:greeting = ', string(Value), ', lives ',
        Redis.TimeToLive('demo:greeting'), ' ms more');
    WriteLn('  visits: ', Redis.Increment('demo:visits'));
    Redis.HashSet('demo:customer:42', 'name', 'Ana');
    Redis.HashSet('demo:customer:42', 'city', 'Recife');
    Redis.HashGetAll('demo:customer:42', Fields);
    WriteLn('  demo:customer:42 = ', Fields.CommaText);

    // 3. a pipeline sends the commands in one write and reads the replies together
    WriteLn('Pipeline');
    Redis.Delete(['demo:counter']);
    Start := Now;
    for I := 1 to 1000 do
      Redis.Increment('demo:counter');
    WriteLn('  1000 INCR one by one: ', Round((Now - Start) * 86400000), ' ms');
    Pipe := Redis.NewPipeline;
    try
      for I := 1 to 1000 do
        Pipe.Add(['INCR', 'demo:counter']);
      Start := Now;
      Replies := Pipe.Execute;
      try
        WriteLn('  1000 INCR in one pipeline: ', Round((Now - Start) * 86400000),
          ' ms, last value ', TRALRedisReply(Replies[Replies.Count - 1]).AsInteger);
      finally
        Replies.Free;
      end;
    finally
      Pipe.Free;
    end;
    Redis.Delete(['demo:greeting', 'demo:visits', 'demo:customer:42', 'demo:counter']);
  finally
    Fields.Free;
    Redis.Free;
  end;
end.
