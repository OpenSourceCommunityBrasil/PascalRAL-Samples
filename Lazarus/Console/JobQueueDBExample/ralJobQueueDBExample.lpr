program ralJobQueueDBExample;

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
  RALTypes, RALDBBase, RALDBModule, RALJobStore, RALJobDBStore, RALJobQueue;

// The jobs live in a table of a SQLite file, not in memory: a job enqueued by
// one run is worked by the next one. Run the program twice.

type
  TWorker = class
    procedure SendMail(Sender: TObject; AJob: TRALJob);
  end;

procedure TWorker.SendMail(Sender: TObject; AJob: TRALJob);
begin
  WriteLn('  working ', string(AJob.Name), ' for ', string(AJob.Payload));
  Flush(Output);
end;

var
  Worker: TWorker;
  DB: TRALDBModule;
  Store: TRALJobDBStore;
  Queue: TRALJobQueue;
  I: Integer;
begin
  Worker := TWorker.Create;
  DB := TRALDBModule.Create(nil);
  Store := TRALJobDBStore.Create(nil);
  Queue := TRALJobQueue.Create(nil);
  try
    // 1. the database that holds the table (the same module the DBWare uses)
    {$IFDEF FPC}
    DB.DatabaseLink := 'SQLDB';
    {$IFDEF LINUX}
    DB.LibLocation := '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0';
    {$ENDIF}
    {$ELSE}
    DB.DatabaseLink := 'FireDAC';
    {$ENDIF}
    DB.DatabaseType := dtSQLite;
    DB.Database := StringRAL(ExtractFilePath(ParamStr(0)) + 'jobs.db');

    // 2. the store: the table is created on the first run (AutoCreate)
    Store.DBModule := DB;
    Store.TableName := 'ral_jobs';
    Store.Open(False);

    // 3. the queue works the jobs of that store
    Queue.Store := Store;
    Queue.Workers := 1;
    Queue.PollInterval := 100;
    Queue.Handlers.AddHandler('mail', Worker.SendMail);

    // 4. an empty table: enqueue and stop before any job is worked
    if Queue.Count(jsReady) = 0 then
    begin
      for I := 1 to 3 do
        Queue.Enqueue('mail', RawByteString('user' + IntToStr(I) + '@example.com'));
      WriteLn('Enqueued ', Queue.Count(jsReady), ' jobs and stopped. Run again.');
    end
    else
    begin
      // 5. the jobs of the previous run are still there: work them
      WriteLn(Queue.Count(jsReady), ' jobs found from a previous run');
      Flush(Output);
      Queue.Active := True;
      I := 0;
      while ((Queue.Count(jsReady) > 0) or (Queue.Count(jsLeased) > 0) or
             (Queue.RunningCount > 0)) and (I < 100) do
      begin
        Sleep(100);
        Inc(I);
      end;
      Queue.Active := False;
      WriteLn('Queue empty.');
    end;
  finally
    Queue.Free;
    Store.Free;
    DB.Free;
    Worker.Free;
  end;
end.
