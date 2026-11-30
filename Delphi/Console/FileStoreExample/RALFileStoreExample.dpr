program RALFileStoreExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALKeyValueStore;

// TRALFileStore is a key-value store that keeps one file per key in a folder, so
// several processes (or servers) on one machine share it: web sessions, rate limits
// and caches can all use it as their Store. TRALMemoryStore has the same methods.
// Two stores on the same folder stand here for two processes.

var
  vA, vB: TRALFileStore;
  vValue: RawByteString;
begin
  vA := TRALFileStore.Create(nil);
  vB := TRALFileStore.Create(nil);
  try
    // 1. the folder holds the keys (a relative one is the executable's); both stores
    //    point to it
    vA.Folder := 'ralfilestoreexample';
    vB.Folder := 'ralfilestoreexample';
    vA.Clear;

    // 2. Put and Get: what one writes the other reads
    vA.Put('greeting', 'hello');
    if vB.Get('greeting', vValue) then
      WriteLn('B reads greeting = ', string(vValue));

    // 3. a TTL in milliseconds: the key vanishes by itself
    vA.Put('token', 'abc', 300);
    WriteLn('token lives ', vB.TimeToLive('token') > 0);
    Sleep(400);
    WriteLn('after 400 ms, B finds token: ', vB.Get('token', vValue));

    // 4. Increment is atomic across processes: the counter of a rate limit
    vA.Increment('hits', 1);
    vB.Increment('hits', 1);
    WriteLn('hits = ', vA.Increment('hits', 1));

    // 5. Delete
    WriteLn('A deletes greeting: ', vA.Delete('greeting'));
    WriteLn('B finds greeting: ', vB.Get('greeting', vValue));
    vA.Clear;
  finally
    vB.Free;
    vA.Free;
  end;
end.
