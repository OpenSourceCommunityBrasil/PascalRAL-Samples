program RALGraphQLDBExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}
  RALfpHTTPServer, RALDBSQLDB,
  {$ELSE}
  RALIndyServer,
  // FireDAC, linked statically for SQLite
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.Stan.Def,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.ConsoleUI.Wait, RALDBFireDAC,
  {$ENDIF}
  RALTypes, RALServer, RALDBBase, RALDBModule, RALGraphQLModule, RALGraphQLDB;

// The tables of a database become GraphQL types, with no schema to write.
// The basics of a server are in ConsoleApplication.

procedure RunSQL(ADB: TRALDBModule; const ASQL: StringRAL);
var
  vDB: TRALDBBase;
  vRows, vLast: Int64RAL;
begin
  vDB := ADB.AcquireDatabase(nil, nil);
  try
    vRows := 0;
    vLast := 0;
    vDB.ExecSQL(ASQL, nil, vRows, vLast);
  finally
    ADB.ReleaseDatabase(vDB);
  end;
end;

var
  Server: TRALServer;
  DB: TRALDBModule;
  GraphQL: TRALGraphQLModule;
  Binding: TRALGraphQLDBBinding;
  DBFile: string;
  IsNew: Boolean;
begin
  DBFile := ExtractFilePath(ParamStr(0)) + 'clients.db';
  IsNew := not FileExists(DBFile);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  DB := TRALDBModule.Create(nil);
  GraphQL := TRALGraphQLModule.Create(nil);
  Binding := TRALGraphQLDBBinding.Create(nil);
  try
    // the database (the same module the DBWare uses)
    {$IFDEF FPC}
    DB.DatabaseLink := 'SQLDB';
    {$IFDEF LINUX}
    DB.LibLocation := '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0';
    {$ENDIF}
    {$ELSE}
    DB.DatabaseLink := 'FireDAC';
    {$ENDIF}
    DB.DatabaseType := dtSQLite;
    DB.Database := StringRAL(DBFile);
    if IsNew then
    begin
      RunSQL(DB, 'create table clients (id integer primary key, name varchar(60) not null, ' +
        'city varchar(40), credit numeric(10,2))');
      RunSQL(DB, 'insert into clients (name, city, credit) values ' +
        '(''Ana'', ''Recife'', 1500.00), (''Bruno'', ''Curitiba'', 320.50), ' +
        '(''Carla'', ''Recife'', 980.00), (''Davi'', ''Natal'', 0)');
    end;

    // 1. the GraphQL endpoint (no SDL and no resolver of our own)
    GraphQL.Server := Server;

    // 2. the binding reads the catalog of each table listed and adds the
    //    type "table=Type" and two Query fields: a list and one row by key
    Binding.DBModule := DB;
    Binding.Tables.Add('clients=Client');
    Binding.MaxRows := 50;
    Binding.Module := GraphQL;

    Server.Port := 8000;
    Server.Active := True;
    WriteLn('GraphQL on http://127.0.0.1:8000/graphql  (database clients.db)');
    WriteLn('Press ENTER to finish');
    ReadLn;
    Server.Active := False;
  finally
    Binding.Free;
    GraphQL.Free;
    DB.Free;
    Server.Free;
  end;
end.
