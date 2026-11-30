object fPrincipal: TfPrincipal
  Left = 0
  Top = 0
  Caption = 'RAL MQTT - mensagens num grid'
  ClientHeight = 300
  ClientWidth = 640
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 13
  object DBGrid1: TDBGrid
    Left = 0
    Top = 0
    Width = 640
    Height = 300
    Align = alClient
    DataSource = DataSource1
    ReadOnly = True
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
  end
  object Client1: TRALMQTTClient
    Active = True
    BrokerURL = 'mqtt://127.0.0.1:1883'
    ClientID = 'ral-dataset-form'
    CleanStart = True
    SessionStore = mskMemory
    Subscriptions = <
      item
        TopicFilter = 'casa/#'
      end>
    Left = 440
    Top = 80
  end
  object Table1: TFDMemTable
    FieldDefs = <
      item
        Name = 'Topic'
        DataType = ftString
        Size = 100
      end
      item
        Name = 'Payload'
        DataType = ftString
        Size = 200
      end
      item
        Name = 'QoS'
        DataType = ftInteger
      end
      item
        Name = 'Retain'
        DataType = ftBoolean
      end
      item
        Name = 'Received'
        DataType = ftDateTime
      end>
    IndexDefs = <>
    Left = 440
    Top = 136
  end
  object DataSource1: TDataSource
    DataSet = Table1
    Left = 440
    Top = 192
  end
  object Link1: TRALMQTTDataSetLink
    Client = Client1
    DataSet = Table1
    MaxRows = 100
    Left = 440
    Top = 248
  end
end
