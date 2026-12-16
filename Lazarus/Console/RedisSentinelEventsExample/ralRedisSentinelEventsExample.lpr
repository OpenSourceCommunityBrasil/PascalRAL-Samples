program ralRedisSentinelEventsExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRedisClient, RALRedisSentinel;

// The events of a Sentinel (package RALStoreRedisPackage): with Active on, the
// TRALRedisSentinel keeps one connection subscribed to the Sentinels' events and tells when
// the master changes (OnMasterSwitch) and when an instance is seen down or up
// (OnInstanceDown, OnInstanceUp). Run it, then stop the master of the group (or ask a
// Sentinel for SENTINEL FAILOVER) and watch the lines. The Sentinels come from RAL_SENTINEL,
// the group from RAL_SENTINEL_MASTER (default ralgrp), the password from
// RAL_SENTINEL_PASSWORD; RAL_SENTINEL_SECONDS (default 60) is how long it listens.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

type
  TWatcher = class
    procedure Switch(Sender: TObject; const AOldHost: StringRAL; AOldPort: IntegerRAL;
      const ANewHost: StringRAL; ANewPort: IntegerRAL);
    procedure Down(Sender: TObject; const AEvent: TRALRedisSentinelEvent);
    procedure Up(Sender: TObject; const AEvent: TRALRedisSentinelEvent);
  end;

procedure TWatcher.Switch(Sender: TObject; const AOldHost: StringRAL; AOldPort: IntegerRAL;
  const ANewHost: StringRAL; ANewPort: IntegerRAL);
begin
  WriteLn('master switch: ', string(AOldHost), ':', AOldPort, ' -> ', string(ANewHost), ':',
    ANewPort);
end;

procedure TWatcher.Down(Sender: TObject; const AEvent: TRALRedisSentinelEvent);
begin
  WriteLn('down: ', string(AEvent.Channel), ' ', string(AEvent.Name));
end;

procedure TWatcher.Up(Sender: TObject; const AEvent: TRALRedisSentinelEvent);
begin
  WriteLn('up: ', string(AEvent.Channel), ' ', string(AEvent.Name));
end;

var
  Sentinel: TRALRedisSentinel;
  Watcher: TWatcher;
  Host: StringRAL;
  Port: IntegerRAL;
  Seconds: Integer;
begin
  if Env('RAL_SENTINEL', '') = '' then
  begin
    WriteLn('Set RAL_SENTINEL (host:port,host:port,...) to the Sentinels of a Redis or Valkey ' +
      'group, and RAL_SENTINEL_MASTER (default ralgrp), RAL_SENTINEL_PASSWORD, ' +
      'RAL_REDIS_PASSWORD. Nothing was connected.');
    Exit;
  end;
  Sentinel := TRALRedisSentinel.Create(nil);
  Watcher := TWatcher.Create;
  try
  Sentinel.Sentinels.CommaText := Env('RAL_SENTINEL', '');
  Sentinel.MasterName := StringRAL(Env('RAL_SENTINEL_MASTER', 'ralgrp'));
  Sentinel.Password := StringRAL(Env('RAL_SENTINEL_PASSWORD', ''));
    Sentinel.OnMasterSwitch := Watcher.Switch;
    Sentinel.OnInstanceDown := Watcher.Down;
    Sentinel.OnInstanceUp := Watcher.Up;
    try
      Sentinel.MasterAddress(Host, Port);
    except
      on E: Exception do
      begin
        WriteLn('No Sentinel answered: ', E.Message);
        Exit;
      end;
    end;
    WriteLn('Master now: ', string(Host), ':', Port);
    // the events: one connection and one thread of the component
    Sentinel.Active := True;
    Seconds := StrToIntDef(Env('RAL_SENTINEL_SECONDS', '60'), 60);
    WriteLn('Listening for ', Seconds, ' s; stop the master or ask SENTINEL FAILOVER...');
    Sleep(Seconds * 1000);
    Sentinel.Active := False;
    WriteLn('Master switches: ', Sentinel.Stats.MasterSwitches, ', +sdown: ',
      Sentinel.Stats.SDownEvents, ', +odown: ', Sentinel.Stats.ODownEvents);
  finally
    Watcher.Free;
    Sentinel.Free;
  end;
end.
