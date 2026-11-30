unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls,
  RALSynopseServer, RALDBModule, RALDBZeos;

type

  { TForm1 }

  TForm1 = class(TForm)
    Label1: TLabel;
    RALDBModule1: TRALDBModule;
    RALSynopseServer1: TRALSynopseServer;
    procedure FormCreate(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  // The pool is set on the module (PoolOptions in the Object Inspector):
  // routes take a connection from it instead of opening one per request.
  // 1. your database
  RALDBModule1.Database := 'mydatabase';
  // 2. your dbserver
  RALDBModule1.Hostname := '192.168.0.1';
  // 3. user and password of the db user (set here only: the designer holds neither)
  RALDBModule1.Username := 'user';
  RALDBModule1.Password := '123456';
  // 4. library of the database client (libpq); empty when it is in the system path
  RALDBModule1.LibLocation := '..\lib\libpq.dll';
  // 5. the pool: up to 20 open connections, reused between requests
  RALDBModule1.PoolOptions.Enabled := True;
  RALDBModule1.PoolOptions.MaxSize := 20;
  // 6. a client's SQL is refused (403) until the server says which runs. For a
  //    real server write RALDBModule1.OnValidateSQL (see the Database example);
  //    here every statement runs, only for the demo
  RALDBModule1.AllowAnySQL := True;
  RALSynopseServer1.Start;
end;

end.
