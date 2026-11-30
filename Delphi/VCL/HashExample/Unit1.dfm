object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'HashExample'
  ClientHeight = 295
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
    Caption = 'Text'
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
    Caption = 'HMAC SHA-2 (click the algorithm)'
  end
  object FlowPanel1: TFlowPanel
    Left = 0
    Top = 91
    Width = 506
    Height = 64
    Align = alTop
    AutoSize = True
    BevelOuter = bvNone
    TabOrder = 2
    object Button1: TButton
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 105
      Height = 25
      Caption = 'HMACSHA2_224'
      Tag = 0
      TabOrder = 0
      OnClick = HashClick
    end
    object Button2: TButton
      AlignWithMargins = True
      Left = 64
      Top = 4
      Width = 105
      Height = 25
      Caption = 'HMACSHA2_256'
      Tag = 1
      TabOrder = 1
      OnClick = HashClick
    end
    object Button3: TButton
      AlignWithMargins = True
      Left = 124
      Top = 4
      Width = 105
      Height = 25
      Caption = 'HMACSHA2_384'
      Tag = 2
      TabOrder = 2
      OnClick = HashClick
    end
    object Button4: TButton
      AlignWithMargins = True
      Left = 184
      Top = 4
      Width = 105
      Height = 25
      Caption = 'HMACSHA2_512'
      Tag = 3
      TabOrder = 3
      OnClick = HashClick
    end
    object Button5: TButton
      AlignWithMargins = True
      Left = 244
      Top = 4
      Width = 121
      Height = 25
      Caption = 'HMACSHA2_512_224'
      Tag = 4
      TabOrder = 4
      OnClick = HashClick
    end
    object Button6: TButton
      AlignWithMargins = True
      Left = 304
      Top = 4
      Width = 121
      Height = 25
      Caption = 'HMACSHA2_512_256'
      Tag = 5
      TabOrder = 5
      OnClick = HashClick
    end
  end
  object Memo1: TMemo
    Left = 0
    Top = 155
    Width = 506
    Height = 140
    Align = alClient
    ScrollBars = ssVertical
    TabOrder = 3
  end
end
