object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'RAL DBPool'
  ClientHeight = 140
  ClientWidth = 340
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 320
    Height = 60
    AutoSize = False
    Caption = 
      'DBModule with a connection pool (PostgreSQL by Zeos), served on ' +
      'port 8000. Configure the module in the Object Inspector or in Fo' +
      'rmCreate.'
    WordWrap = True
  end
  object RALSynopseServer1: TRALSynopseServer
    Active = False
    Port = 8000
    Left = 40
    Top = 88
  end
  object RALDBModule1: TRALDBModule
    Server = RALSynopseServer1
    Domain = '/db'
    DatabaseLink = 'Zeos'
    DatabaseType = dtPostgreSQL
    PoolOptions.Enabled = True
    PoolOptions.MaxSize = 20
    Port = 0
    Username = 'postgres'
    Left = 144
    Top = 88
  end
end
