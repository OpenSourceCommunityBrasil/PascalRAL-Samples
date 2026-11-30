object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'Crypto plugin - client'
  ClientHeight = 260
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object Edit1: TEdit
    Left = 8
    Top = 16
    Width = 220
    Height = 23
    TabOrder = 0
    Text = 'hello'
  end
  object Button1: TButton
    Left = 236
    Top = 15
    Width = 80
    Height = 25
    Caption = 'Encrypted'
    TabOrder = 1
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 322
    Top = 15
    Width = 80
    Height = 25
    Caption = 'In clear'
    TabOrder = 2
    OnClick = Button2Click
  end
  object Memo1: TMemo
    Left = 8
    Top = 52
    Width = 394
    Height = 196
    ScrollBars = ssVertical
    TabOrder = 3
  end
  object cliente: TRALClient
    BaseURL.Strings = (
      'http://localhost:8000')
    CriptoOptions.CriptType = crAES256
    CriptoOptions.Key = 'my secret key'
    EngineType = 'Indy'
    KeepAlive = True
    Left = 352
    Top = 120
  end
end
