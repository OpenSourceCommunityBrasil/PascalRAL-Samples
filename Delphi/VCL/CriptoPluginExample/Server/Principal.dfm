object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'Crypto plugin - server'
  ClientHeight = 80
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object lInfo: TLabel
    Left = 16
    Top = 24
    Width = 330
    Height = 15
    Caption = 'POST http://localhost:8000/echo, body encrypted with AES-256'
  end
  object Server: TRALIndyServer
    Port = 8000
    Left = 360
    Top = 8
  end
  object CriptoPlugin: TRALCriptoPlugin
    Server = Server
    Key = 'my secret key'
    Left = 360
    Top = 40
  end
end
