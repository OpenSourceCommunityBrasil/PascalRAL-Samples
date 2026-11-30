program RALChatStoreExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}
  RALDBSQLDB,
  {$ELSE}
  // FireDAC, linked statically for SQLite
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.Stan.Def,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.ConsoleUI.Wait, RALDBFireDAC,
  {$ENDIF}
  RALTypes, RALKeyValueStore, RALDBBase, RALDBModule, RALChatBot, RALChatStore, RALChatDBStore;

// Where a chat bot keeps the state of its conversations (the sessions). The
// default is memory: restart the program and every conversation starts over.
// Run it with "file" or "db" as the argument, twice: the second run remembers.

var
  Bot: TRALChatBot;
  Store: TRALKeyValueStore;
  DB: TRALDBModule;
  Mode, Visits: StringRAL;
begin
  Mode := 'file';
  if ParamCount > 0 then
    Mode := StringRAL(ParamStr(1));
  Bot := TRALChatBot.Create(nil);
  DB := nil;
  Store := nil;
  try
    if Mode = 'db' then
    begin
      // 1b. in a table of a database: several instances may share it
      DB := TRALDBModule.Create(nil);
      {$IFDEF FPC}
      DB.DatabaseLink := 'SQLDB';
      {$IFDEF LINUX}
      DB.LibLocation := '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0';
      {$ENDIF}
      {$ELSE}
      DB.DatabaseLink := 'FireDAC';
      {$ENDIF}
      DB.DatabaseType := dtSQLite;
      DB.Database := StringRAL(ExtractFilePath(ParamStr(0)) + 'chat.db');
      Store := TRALChatDBStore.Create(nil);
      TRALChatDBStore(Store).DBModule := DB;
    end
    else
    begin
      // 1a. in memory with a journal file, read back when it is set
      Store := TRALChatStore.Create(nil);
      TRALChatStore(Store).PersistFile := ExtractFilePath(ParamStr(0)) + 'chat.journal';
    end;

    // 2. the bot keeps its sessions in that store
    Bot.Store := Store;

    // 3. the state of one conversation: channel "console", chat "ana"
    Visits := Bot.Sessions.GetValue('console', 'ana', 'visits');
    if Visits = '' then
      Visits := '0';
    WriteLn('store: ', Mode, ', visits of ana before this run: ', string(Visits));
    Bot.Sessions.SetValue('console', 'ana', 'visits', StringRAL(IntToStr(StrToInt(string(Visits)) + 1)));
    WriteLn('visits of ana now: ', string(Bot.Sessions.GetValue('console', 'ana', 'visits')));
  finally
    Bot.Free;
    Store.Free;
    DB.Free;
  end;
end.
