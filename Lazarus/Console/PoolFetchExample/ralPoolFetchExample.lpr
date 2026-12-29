program ralPoolFetchExample;

{ FetchQuery, FetchConnection and Dismiss: the code of the application borrows a
  query, or the connection, from the pool of a TRALDBModule, uses the component
  of the library itself, and gives it back. No server is needed for it. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}
  sqldb, RALDBSQLDB,
  {$ELSE}
  // FireDAC, linked statically for SQLite
  FireDAC.Comp.Client, FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.ConsoleUI.Wait,
  RALDBFireDAC,
  {$ENDIF}
  RALTypes, RALDBBase, RALDBPool, RALDBModule;

type
  { the classes of the library behind DatabaseLink: the pool hands out these }
  {$IFDEF FPC}
  TPoolQuery = TSQLQuery;
  TPoolConnection = TSQLConnection;
  {$ELSE}
  TPoolQuery = TFDQuery;
  TPoolConnection = TFDConnection;
  {$ENDIF}

procedure ShowPool(APool: TRALDBConnectionPool; const AWhen: string);
begin
  Writeln(AWhen, ': in use ', APool.InUseCount, ', free ', APool.AvailableCount,
    ', opened so far ', APool.TotalCreated);
end;

var
  vModule: TRALDBModule;
  vPool: TRALDBConnectionPool;
  vConnection: TPoolConnection;
  vQuery: TPoolQuery;
  vInt: Integer;
  vFile: string;
begin
  vFile := ExtractFilePath(ParamStr(0)) + 'poolfetch.db';
  DeleteFile(vFile);
  vModule := TRALDBModule.Create(nil);
  try
    // 1. the module holds the database and the pool: up to 5 connections
    vModule.DatabaseLink := {$IFDEF FPC}'SQLDB'{$ELSE}'FireDAC'{$ENDIF};
    vModule.DatabaseType := dtSQLite;
    vModule.Database := StringRAL(vFile);
    {$IFDEF LINUX}
    vModule.LibLocation := '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0';
    {$ENDIF}
    vModule.PoolOptions.Enabled := True;
    vModule.PoolOptions.MaxSize := 5;
    vPool := vModule.Pool;

    // 2. the connection, already open: a transaction with two commands
    vConnection := vPool.FetchConnection as TPoolConnection;
    try
      {$IFNDEF FPC}
      vConnection.StartTransaction; // sqldb starts it by itself
      {$ENDIF}
      vConnection.{$IFDEF FPC}ExecuteDirect{$ELSE}ExecSQL{$ENDIF}(
        'create table product (id integer primary key, name varchar(30))');
      vConnection.{$IFDEF FPC}ExecuteDirect{$ELSE}ExecSQL{$ENDIF}(
        'insert into product values (1, ''pen'')');
      vConnection.{$IFDEF FPC}Transaction.{$ENDIF}Commit;
    finally
      // what was not committed is undone; the connection is of the pool, never free it
      vPool.Dismiss(vConnection);
    end;
    ShowPool(vPool, 'after the connection');

    // 3. a query, ready to use: Dismiss closes it, frees it and gives the
    //    connection back. A write needs no commit
    vQuery := vPool.FetchQuery as TPoolQuery;
    try
      vQuery.SQL.Text := 'insert into product values (2, ''notebook'')';
      vQuery.ExecSQL;
      vQuery.SQL.Text := 'select id, name from product order by id';
      vQuery.Open;
      while not vQuery.Eof do
      begin
        Writeln('  ', vQuery.Fields[0].AsInteger, ' ', vQuery.Fields[1].AsString);
        vQuery.Next;
      end;
      ShowPool(vPool, 'with the query');
    finally
      vPool.Dismiss(vQuery);
    end;

    // 4. ten more, one after the other: the same connection serves them all
    for vInt := 1 to 10 do
    begin
      vQuery := vPool.FetchQuery as TPoolQuery;
      try
        vQuery.SQL.Text := 'select count(*) from product';
        vQuery.Open;
      finally
        vPool.Dismiss(vQuery);
      end;
    end;
    ShowPool(vPool, 'after ten queries');
  finally
    vModule.Free;
    DeleteFile(vFile);
  end;
end.
