object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'RAL MQTT - a'#231#245'es do cliente'
  ClientHeight = 300
  ClientWidth = 640
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  TextHeight = 13
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 640
    Height = 41
    Align = alTop
    TabOrder = 0
    object btnConectar: TButton
      Left = 12
      Top = 8
      Width = 90
      Height = 25
      Action = actConectar
      TabOrder = 0
    end
    object btnDesconectar: TButton
      Left = 108
      Top = 8
      Width = 90
      Height = 25
      Action = actDesconectar
      TabOrder = 1
    end
    object btnLigar: TButton
      Left = 224
      Top = 8
      Width = 110
      Height = 25
      Action = actLigar
      TabOrder = 2
    end
    object btnDesligar: TButton
      Left = 340
      Top = 8
      Width = 110
      Height = 25
      Action = actDesligar
      TabOrder = 3
    end
  end
  object mMensagens: TMemo
    Left = 0
    Top = 41
    Width = 640
    Height = 259
    Align = alClient
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object Client1: TRALMQTTClient
    BrokerURL = 'mqtt://127.0.0.1:1883'
    ClientID = 'ral-actions-form'
    CleanStart = True
    SessionStore = mskMemory
    Subscriptions = <
      item
        MessagesControl = mMensagens
        TopicFilter = 'casa/#'
      end>
    Publications = <
      item
        Name = 'ligar'
        Payload = 'ligada'
        Topic = 'casa/sala/luz'
      end
      item
        Name = 'desligar'
        Payload = 'desligada'
        Topic = 'casa/sala/luz'
      end>
    Left = 440
    Top = 96
  end
  object ActionList1: TActionList
    Left = 440
    Top = 152
    object actConectar: TRALMQTTConnect
      Caption = 'Conectar'
      Client = Client1
    end
    object actDesconectar: TRALMQTTDisconnect
      Caption = 'Desconectar'
      Client = Client1
    end
    object actLigar: TRALMQTTPublish
      Caption = 'Ligar a luz'
      Client = Client1
      Publication = 'ligar'
    end
    object actDesligar: TRALMQTTPublish
      Caption = 'Desligar a luz'
      Client = Client1
      Publication = 'desligar'
    end
  end
end
