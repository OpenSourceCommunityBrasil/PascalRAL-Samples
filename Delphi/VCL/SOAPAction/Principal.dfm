object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'RAL SOAP - a'#231#227'o do cliente'
  ClientHeight = 300
  ClientWidth = 480
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 480
    Height = 41
    Align = alTop
    TabOrder = 0
    object btnSomar: TButton
      Left = 12
      Top = 8
      Width = 110
      Height = 25
      Action = actSomar
      TabOrder = 0
    end
  end
  object mResultado: TMemo
    Left = 0
    Top = 41
    Width = 480
    Height = 259
    Align = alClient
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object Client1: TRALSOAPClient
    BaseURL.Strings = (
      'http://127.0.0.1:8000'
    )
    EngineType = 'Indy'
    Namespace = 'urn:calc'
    ServicePath = '/calc'
    Operations = <
      item
        Name = 'Somar'
        Params = <
          item
            Name = 'a'
            ParamType = prtInteger
            Value = '2'
          end
          item
            Name = 'b'
            ParamType = prtInteger
            Value = '3'
          end>
        Results = <
          item
            Name = 'SomarResult'
          end>
      end>
    Security.Password = 's3cret'
    Security.PasswordType = wptDigest
    Security.UserName = 'alice'
    OnSOAPResponse = Client1SOAPResponse
    Left = 360
    Top = 96
  end
  object ActionList1: TActionList
    Left = 360
    Top = 152
    object actSomar: TRALSOAPExecute
      Caption = 'Somar 2 + 3'
      Client = Client1
      Operation = 'Somar'
    end
  end
end
