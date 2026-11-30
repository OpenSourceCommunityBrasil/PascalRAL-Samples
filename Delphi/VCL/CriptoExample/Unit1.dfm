object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'CriptoExample'
  ClientHeight = 360
  ClientWidth = 506
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object Label1: TLabel
    Left = 0
    Top = 0
    Width = 506
    Height = 15
    Align = alTop
    Caption = 'Text (to encrypt, decrypt or encode)'
  end
  object Edit1: TEdit
    Left = 0
    Top = 15
    Width = 506
    Height = 23
    Align = alTop
    TabOrder = 0
    TextHint = 'Text'
  end
  object Label2: TLabel
    Left = 0
    Top = 38
    Width = 506
    Height = 15
    Align = alTop
    Caption = 'Key'
  end
  object Edit2: TEdit
    Left = 0
    Top = 53
    Width = 506
    Height = 23
    Align = alTop
    TabOrder = 1
    TextHint = 'Key'
  end
  object Label3: TLabel
    Left = 0
    Top = 76
    Width = 506
    Height = 15
    Align = alTop
    Caption = 'Encrypt (AES, the result is base64)'
  end
  object FlowPanel1: TFlowPanel
    Left = 0
    Top = 91
    Width = 506
    Height = 33
    Align = alTop
    AutoSize = True
    BevelOuter = bvNone
    TabOrder = 2
    object Button1: TButton
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES128'
      Tag = 1
      TabOrder = 0
      OnClick = EncryptClick
    end
    object Button2: TButton
      AlignWithMargins = True
      Left = 64
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES192'
      Tag = 2
      TabOrder = 1
      OnClick = EncryptClick
    end
    object Button3: TButton
      AlignWithMargins = True
      Left = 124
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES256'
      Tag = 3
      TabOrder = 2
      OnClick = EncryptClick
    end
  end
  object Label4: TLabel
    Left = 0
    Top = 124
    Width = 506
    Height = 15
    Align = alTop
    Caption = 'Decrypt'
  end
  object FlowPanel2: TFlowPanel
    Left = 0
    Top = 139
    Width = 506
    Height = 33
    Align = alTop
    AutoSize = True
    BevelOuter = bvNone
    TabOrder = 3
    object Button4: TButton
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES128'
      Tag = 1
      TabOrder = 0
      OnClick = DecryptClick
    end
    object Button5: TButton
      AlignWithMargins = True
      Left = 64
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES192'
      Tag = 2
      TabOrder = 1
      OnClick = DecryptClick
    end
    object Button6: TButton
      AlignWithMargins = True
      Left = 124
      Top = 4
      Width = 60
      Height = 25
      Caption = 'AES256'
      Tag = 3
      TabOrder = 2
      OnClick = DecryptClick
    end
  end
  object Label5: TLabel
    Left = 0
    Top = 172
    Width = 506
    Height = 15
    Align = alTop
    Caption = 'Base64'
  end
  object FlowPanel3: TFlowPanel
    Left = 0
    Top = 187
    Width = 506
    Height = 33
    Align = alTop
    AutoSize = True
    BevelOuter = bvNone
    TabOrder = 4
    object Button7: TButton
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 60
      Height = 25
      Caption = 'Encode'
      Tag = 0
      TabOrder = 0
      OnClick = EncodeClick
    end
    object Button8: TButton
      AlignWithMargins = True
      Left = 64
      Top = 4
      Width = 60
      Height = 25
      Caption = 'Decode'
      Tag = 0
      TabOrder = 1
      OnClick = DecodeClick
    end
  end
  object Memo1: TMemo
    Left = 0
    Top = 220
    Width = 506
    Height = 140
    Align = alClient
    ScrollBars = ssVertical
    TabOrder = 5
  end
end
