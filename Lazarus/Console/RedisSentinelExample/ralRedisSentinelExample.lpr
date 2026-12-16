program ralRedisSentinelExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRedisClient, RALRedisSentinel;

// Redis or Valkey behind Sentinel with PascalRAL (package RALStoreRedisPackage): a
// TRALRedisSentinel asks the Sentinels where the master is, and the TRALRedisClient that
// points to it connects there. The Sentinels come from RAL_SENTINEL (host:port,host:port),
// the group from RAL_SENTINEL_MASTER (default ralgrp), the Sentinels' password from
// RAL_SENTINEL_PASSWORD and the nodes' password from RAL_REDIS_PASSWORD (they are two
// passwords). Without RAL_SENTINEL the program says what is missing and ends.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Sentinel: TRALRedisSentinel;
  Redis: TRALRedisClient;
  Replicas: TStringList;
  Host: StringRAL;
  Port: IntegerRAL;
  Value: RawByteString;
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
  Replicas := TStringList.Create;
  try
    // 1. the Sentinels, the group and their password
  Sentinel.Sentinels.CommaText := Env('RAL_SENTINEL', '');
  Sentinel.MasterName := StringRAL(Env('RAL_SENTINEL_MASTER', 'ralgrp'));
  Sentinel.Password := StringRAL(Env('RAL_SENTINEL_PASSWORD', ''));

    // 2. where the master and the replicas are now
    try
      Sentinel.MasterAddress(Host, Port);
    except
      on E: Exception do
      begin
        WriteLn('No Sentinel answered: ', E.Message);
        Exit;
      end;
    end;
    WriteLn('Master: ', string(Host), ':', Port);
    Sentinel.Replicas(Replicas);
    WriteLn('Replicas: ', Replicas.CommaText);

    // 3. the client follows the Sentinel: no Host or Port, and the nodes' own password
    Redis.Sentinel := Sentinel;
    Redis.Password := StringRAL(Env('RAL_REDIS_PASSWORD', ''));
    Redis.SetValue('demo:sentinel', 'written through the master', 60000);
    if Redis.GetValue('demo:sentinel', Value) then
      WriteLn('demo:sentinel = ', string(Value));
    Redis.Delete(['demo:sentinel']);
    WriteLn('Master switches seen: ', Sentinel.Stats.MasterSwitches,
      ', failover retries by the client: ', Redis.Stats.FailoverRetries);
  finally
    Replicas.Free;
    Redis.Free;
    Sentinel.Free;
  end;
end.
