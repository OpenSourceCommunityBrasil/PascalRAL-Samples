object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'RAL Basic Server - mORMot2'
  ClientHeight = 90
  ClientWidth = 403
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 13
  object lServerPath: TLabel
    Left = 8
    Top = 56
    Width = 38
    Height = 13
    Caption = 'Offline'
  end
  object lePort: TLabeledEdit
    Left = 8
    Top = 24
    Width = 89
    Height = 21
    EditLabel.Width = 20
    EditLabel.Height = 13
    EditLabel.Caption = 'Port'
    TabOrder = 0
    Text = '8000'
  end
  object ToggleSwitch1: TToggleSwitch
    Left = 323
    Top = 8
    Width = 72
    Height = 20
    TabOrder = 1
    OnClick = ToggleSwitch1Click
  end
  object Server: TRALSynopseServer
    Active = False
    Port = 8000
    Left = 192
    Top = 8
  end
end
