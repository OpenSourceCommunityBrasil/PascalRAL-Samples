unit Unit1;

interface

uses
  System.SysUtils, System.Classes, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls,
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.DApt,
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.VCLUI.Wait,

  // the engine of the server: this folder uses mORMot2
  RALSynopseServer,

  // DBWare: the module, the FireDAC driver and the storage the datasets travel in
  RALTypes, RALRequest, RALDBModule, RALDBFireDAC, RALStorageBIN;

type
  TRALForm1 = class(TForm)
    Label1: TLabel;
    server: TRALSynopseServer;
    DBModule: TRALDBModule;
    procedure FormCreate(Sender: TObject);
    procedure DBModuleValidateSQL(ASender: TObject; ARequest: TRALRequest;
      const ASQL: StringRAL; var AAllow: Boolean);
  private
    FDBFile: string;
    procedure CreateDatabase;
  end;

var
  RALForm1: TRALForm1;

implementation

{$R *.dfm}

procedure TRALForm1.FormCreate(Sender: TObject);
begin
  // The basics of a server are in ConsoleApplication. Here the server only
  // hosts the DBWare module.
  // 1. the SQLite file sits next to the executable and is created on the first run
  FDBFile := ExtractFilePath(ParamStr(0)) + 'banco.db';
  CreateDatabase;
  // 2. the module (in the Object Inspector: Domain '/db', DatabaseLink 'FireDAC',
  //    DatabaseType dtSQLite, OnValidateSQL) only needs the file
  DBModule.Database := StringRAL(FDBFile);
  server.Start;
end;

procedure TRALForm1.DBModuleValidateSQL(ASender: TObject; ARequest: TRALRequest;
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

procedure TRALForm1.CreateDatabase;
var
  vNew: Boolean;
  vConn: TFDConnection;
begin
  vNew := not FileExists(FDBFile);
  vConn := TFDConnection.Create(nil);
  try
    vConn.DriverName := 'SQLite';
    vConn.Params.Database := FDBFile;
    vConn.ExecSQL('create table if not exists clientes (codigo varchar(10), nome varchar(100))');
    if vNew then
    begin
      vConn.ExecSQL('insert into clientes values (''1'', ''Ana'')');
      vConn.ExecSQL('insert into clientes values (''2'', ''Bruno'')');
      vConn.ExecSQL('insert into clientes values (''3'', ''Carla'')');
    end;
  finally
    vConn.Free;
  end;
end;

end.
