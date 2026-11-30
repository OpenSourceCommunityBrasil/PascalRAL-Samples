unit uprincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, DBGrids, StdCtrls,
  DBCtrls, DB, RALStorageBIN, RALDBConnection, RALDBBufDataset, RALClient,
  RALAuthentication, RALfpHTTPClient;

// A client of the DBWare server of LCL/Database/server: the dataset is a
// TRALDBBufDataset (package RALDBSQLDBPackage), the memtable of Lazarus that needs
// no Zeos. Everything is wired in the form (uprincipal.lfm):
//  - cliente (TRALClient) knows the server and logs in with JWT;
//  - conexao (TRALDBConnection) points the dataset at the /db module;
//  - ralmem (TRALDBBufDataset) has the SQL, the table to update and the storage.

type

  { TForm1 }

  TForm1 = class(TForm)
    Button4: TButton;
    Button5: TButton;
    DBNavigator1: TDBNavigator;
    dsmem: TDataSource;
    DBGrid1: TDBGrid;
    conexao: TRALDBConnection;
    cliente: TRALClient;
    Label1: TLabel;
    RALClientBasicAuth1: TRALClientBasicAuth;
    RALClientJWTAuth1: TRALClientJWTAuth;
    RALStorageBINLink1: TRALStorageBINLink;
    ralmem: TRALDBBufDataset;
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.Button4Click(Sender: TObject);
begin
  // 2. send what was inserted, edited and deleted back to the server
  ralmem.ApplyUpdates;
end;

procedure TForm1.Button5Click(Sender: TObject);
var
  tempo: int64;
begin
  // 1. the SQL runs on the server and the answer fills the dataset
  ralmem.Close;
  ralmem.SQL.Text := 'select * from clientes';
  tempo := GetTickCount64;
  ralmem.Open;
  tempo := GetTickCount64 - tempo;
  Label1.Caption := IntToStr(tempo) + ' ms';
end;

end.
