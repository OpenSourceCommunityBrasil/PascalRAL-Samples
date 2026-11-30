program ralRedisStoreExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRedisClient, RALRedisStore;

// TRALRedisStore (package RALStoreRedisPackage) is the key-value store that the RAL
// plugins use for what several servers must share (a rate limit, a cache, a session),
// kept in Redis or Valkey. Here two stores, as two servers behind a balancer would have,
// count one client together. The server comes from RAL_REDIS_HOST, RAL_REDIS_PORT
// (default 6379) and RAL_REDIS_PASSWORD (default none). Without RAL_REDIS_HOST the
// program says what is missing and ends. The commands are in RedisExample.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Redis: TRALRedisClient;
  StoreA, StoreB: TRALRedisStore;
  I, Allowed: Integer;
begin
  if Env('RAL_REDIS_HOST', '') = '' then
  begin
    WriteLn('Set RAL_REDIS_HOST (and RAL_REDIS_PORT, RAL_REDIS_PASSWORD) to a Redis or ' +
      'Valkey server. Nothing was connected.');
    Exit;
  end;
  Redis := TRALRedisClient.Create(nil);
  StoreA := TRALRedisStore.Create(nil);
  StoreB := TRALRedisStore.Create(nil);
  try
    // 1. the client that talks to Redis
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

    // 2. two stores on the same client and the same prefix: the same keys
    StoreA.Client := Redis;
    StoreB.Client := Redis;
    StoreA.KeyPrefix := 'demo:limit:';
    StoreB.KeyPrefix := 'demo:limit:';
    StoreA.Clear;

    // 3. Increment(key, amount, ttl) is atomic in the server; the key lives 60 s
    Allowed := 0;
    for I := 1 to 4 do
    begin
      if StoreA.Increment('client-1', 1, 60000) <= 5 then
        Inc(Allowed);
      if StoreB.Increment('client-1', 1, 60000) <= 5 then
        Inc(Allowed);
    end;
    WriteLn('8 requests on two servers, ', Allowed, ' allowed (the limit is 5)');
    StoreA.Clear;
  finally
    StoreB.Free;
    StoreA.Free;
    Redis.Free;
  end;
end.
