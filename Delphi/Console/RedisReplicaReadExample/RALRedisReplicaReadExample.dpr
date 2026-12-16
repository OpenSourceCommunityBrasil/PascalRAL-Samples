program RALRedisReplicaReadExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRedisClient, RALRedisSentinel;

// Reading from the replicas (package RALStoreRedisPackage): with ReadMode set to
// rrmReplica the read commands (GetValue, HashGet, TimeToLive...) go to the replicas the
// Sentinel names, in turn, and writes keep going to the master. rrmReplicaPreferred falls
// back to the master when no replica answers. A replica may be a little behind the master
// (replication is asynchronous). The Sentinels come from RAL_SENTINEL, the group from
// RAL_SENTINEL_MASTER (default ralgrp), the passwords from RAL_SENTINEL_PASSWORD and
// RAL_REDIS_PASSWORD.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Sentinel: TRALRedisSentinel;
  Redis: TRALRedisClient;
  Value: RawByteString;
  I, Found: Integer;
begin
  if Env('RAL_SENTINEL', '') = '' then
  begin
    WriteLn('Set RAL_SENTINEL (host:port,host:port,...) to the Sentinels of a Redis or Valkey ' +
      'group, and RAL_SENTINEL_MASTER (default ralgrp), RAL_SENTINEL_PASSWORD, ' +
      'RAL_REDIS_PASSWORD. Nothing was connected.');
    Exit;
  end;
  Sentinel := TRALRedisSentinel.Create(nil);
  Redis := TRALRedisClient.Create(nil);
  try
  Sentinel.Sentinels.CommaText := Env('RAL_SENTINEL', '');
  Sentinel.MasterName := StringRAL(Env('RAL_SENTINEL_MASTER', 'ralgrp'));
  Sentinel.Password := StringRAL(Env('RAL_SENTINEL_PASSWORD', ''));
    Redis.Sentinel := Sentinel;
    Redis.Password := StringRAL(Env('RAL_REDIS_PASSWORD', ''));
    // writes go to the master whatever the ReadMode
    try
      Redis.SetValue('demo:replica', 'copied', 60000);
    except
      on E: Exception do
      begin
        WriteLn('Could not write: ', E.Message);
        Exit;
      end;
    end;
    Sleep(300); // the replicas copy the value
    Redis.ReadMode := rrmReplicaPreferred;
    Found := 0;
    for I := 1 to 20 do
      if Redis.GetValue('demo:replica', Value) then
        Inc(Found);
    WriteLn('20 reads, ', Found, ' found; ', Redis.Stats.ReplicaReads,
      ' answered by a replica, ', Redis.Stats.ReplicaFallbacks, ' fell back to the master');
    Redis.ReadMode := rrmMaster;
    Redis.Delete(['demo:replica']);
  finally
    Redis.Free;
    Sentinel.Free;
  end;
end.
