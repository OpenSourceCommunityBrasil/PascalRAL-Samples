object RALForm1: TRALForm1
  Left = 0
  Top = 0
  Caption = 'Database Server (mORMot2)'
  ClientHeight = 60
  ClientWidth = 360
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object Label1: TLabel
    Left = 16
    Top = 20
    Width = 244
    Height = 15
    Caption = 'DBWare on http://localhost:8000/db (SQLite)'
  end
  object server: TRALSynopseServer
    Port = 8000
    Left = 296
    Top = 8
  end
  object DBModule: TRALDBModule
    Server = server
    Domain = '/db'
    DatabaseLink = 'FireDAC'
    DatabaseType = dtSQLite
    OnValidateSQL = DBModuleValidateSQL
    Port = 0
    Left = 296
    Top = 56
  end
end
