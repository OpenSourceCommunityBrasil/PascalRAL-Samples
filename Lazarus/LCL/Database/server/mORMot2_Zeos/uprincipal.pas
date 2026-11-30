unit uprincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, StdCtrls, ZConnection,

  // the engine of the server: this folder uses mORMot2
  RALSynopseServer,

  // DBWare: the module, the Zeos driver and the storage the datasets travel in
  RALTypes, RALRequest, RALDBModule, RALDBZeos, RALStorageBIN;

type

  { TForm1 }

  TForm1 = class(TForm)
    Label1: TLabel;
    ZConnection1: TZConnection;
    server: TRALSynopseServer;
    dbmodule: TRALDBModule;
    procedure FormCreate(Sender: TObject);
    procedure dbmoduleValidateSQL(ASender: TObject; ARequest: TRALRequest;
      const ASQL: StringRAL; var AAllow: Boolean);
  private
    procedure CreateDatabase(const AFile: string);
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
var
  vFile: string;
begin
  // The basics of a server are in ConsoleApplication. Here the server only
  // hosts the DBWare module.
  // 1. the SQLite file sits next to the executable and is created on the first run
  vFile := ExtractFilePath(ParamStr(0)) + 'banco.db';
  CreateDatabase(vFile);
  // 2. the module (in the Object Inspector: Domain '/db', DatabaseLink 'Zeos',
  //    DatabaseType dtSQLite, OnValidateSQL) only needs the file
  dbmodule.Database := vFile;
  server.Start;
end;

procedure TForm1.dbmoduleValidateSQL(ASender: TObject; ARequest: TRALRequest;
  const ASQL: StringRAL; var AAllow: Boolean);
var
  vSQL, vVerb: string;
begin
  // 3. the SQL a client sends is refused (403) until the server says which runs:
  //    only one statement (no ';') of select, insert, update or delete that
  //    names the table clientes
  vSQL := LowerCase(Trim(string(ASQL)));
  vVerb := Copy(vSQL, 1, 6);
  AAllow := (Pos('clientes', vSQL) > 0) and (Pos(';', vSQL) = 0) and
    ((vVerb = 'select') or (vVerb = 'insert') or (vVerb = 'update') or
     (vVerb = 'delete'));
end;

procedure TForm1.CreateDatabase(const AFile: string);
var
  vNew: Boolean;
begin
  vNew := not FileExists(AFile);
  ZConnection1.Database := AFile;
  ZConnection1.Connect;
  try
    ZConnection1.ExecuteDirect('create table if not exists clientes (codigo varchar(10), nome varchar(100))');
    if vNew then
    begin
      ZConnection1.ExecuteDirect('insert into clientes values (''1'', ''Ana'')');
      ZConnection1.ExecuteDirect('insert into clientes values (''2'', ''Bruno'')');
      ZConnection1.ExecuteDirect('insert into clientes values (''3'', ''Carla'')');
    end;
  finally
    ZConnection1.Disconnect;
  end;
end;

end.
