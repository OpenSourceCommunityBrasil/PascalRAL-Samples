unit uprincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, DBGrids, DBCtrls, DB,

  // the client and its engine (fpHTTP), the connection to the module, the Zeos
  // memtable and the storage the answer travels in
  RALClient, RALfpHTTPClient, RALDBConnection, RALDBZeosMemTable, RALStorageBIN;

type

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    DBGrid1: TDBGrid;
    DBNavigator1: TDBNavigator;
    Label1: TLabel;
    dsmem: TDataSource;
    cliente: TRALClient;
    conexao: TRALDBConnection;
    RALStorageBINLink1: TRALStorageBINLink;
    zral_mem: TRALDBZMemTable;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.Button1Click(Sender: TObject);
var
  vTick: QWord;
begin
  // The wiring is in the form: cliente knows the server (BaseURL), conexao points
  // to the module (ModuleRoute '/db') and zral_mem has RALConnection, Storage
  // (BIN) and UpdateTable.
  // 1. the SQL runs on the server; the answer fills the memtable (and the grid)
  zral_mem.Close;
  zral_mem.SQL.Text := 'select * from clientes';
  vTick := GetTickCount64;
  zral_mem.Open;
  Label1.Caption := IntToStr(GetTickCount64 - vTick) + ' ms';
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  // 2. what was inserted, edited or deleted in the grid goes back to the server
  //    (the server must allow those statements: OnValidateSQL)
  zral_mem.ApplyUpdates;
end;

end.
