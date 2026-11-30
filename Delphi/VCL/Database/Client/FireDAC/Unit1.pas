unit Unit1;

interface

uses
  System.SysUtils, System.Classes, System.Diagnostics,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, Vcl.DBCtrls,
  Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,

  // the client and its engine (Indy), the connection to the module and the
  // storage the answer travels in
  RALClient, RALIndyClient, RALDBConnection, RALStorageBIN, RALDBFiredacMemTable;

type
  TForm1 = class(TForm)
    DBGrid1: TDBGrid;
    DBNavigator1: TDBNavigator;
    Button1: TButton;
    Button2: TButton;
    Label1: TLabel;
    DataSource1: TDataSource;
    RALClient1: TRALClient;
    RALDBConnection1: TRALDBConnection;
    RALStorageBINLink1: TRALStorageBINLink;
    MemTable: TRALDBFDMemTable;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.Button1Click(Sender: TObject);
var
  vWatch: TStopwatch;
begin
  // The wiring is in the form: RALClient1 knows the server (BaseURL), RALDBConnection1
  // points to the module (ModuleRoute '/db') and MemTable has RALConnection, Storage
  // (BIN) and UpdateTable.
  // 1. the SQL runs on the server; the answer fills the memtable (and the grid)
  MemTable.Close;
  MemTable.SQL.Text := 'select * from clientes';
  vWatch := TStopwatch.StartNew;
  MemTable.Open;
  Label1.Caption := vWatch.ElapsedMilliseconds.ToString + ' ms';
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  // 2. what was inserted, edited or deleted in the grid goes back to the server
  //    (the server must allow those statements: OnValidateSQL)
  MemTable.ApplyUpdates;
end;

end.
