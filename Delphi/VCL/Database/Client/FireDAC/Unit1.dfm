object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Database Client (FireDAC)'
  ClientHeight = 309
  ClientWidth = 560
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object Label1: TLabel
    Left = 183
    Top = 280
    Width = 3
    Height = 15
  end
  object DBGrid1: TDBGrid
    Left = 8
    Top = 8
    Width = 545
    Height = 232
    DataSource = DataSource1
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
  end
  object Button1: TButton
    Left = 8
    Top = 276
    Width = 75
    Height = 25
    Caption = 'Open'
    TabOrder = 1
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 89
    Top = 276
    Width = 88
    Height = 25
    Caption = 'Apply Updates'
    TabOrder = 2
    OnClick = Button2Click
  end
  object DBNavigator1: TDBNavigator
    Left = 8
    Top = 245
    Width = 300
    Height = 25
    DataSource = DataSource1
    VisibleButtons = [nbInsert, nbDelete, nbEdit, nbPost]
    TabOrder = 3
  end
  object RALClient1: TRALClient
    BaseURL.Strings = (
      'http://localhost:8000')
    EngineType = 'Indy'
    Left = 456
    Top = 264
  end
  object DataSource1: TDataSource
    DataSet = MemTable
    Left = 504
    Top = 264
  end
  object RALDBConnection1: TRALDBConnection
    Client = RALClient1
    ModuleRoute = '/db'
    Left = 408
    Top = 264
  end
  object RALStorageBINLink1: TRALStorageBINLink
    FieldCharCase = fcNone
    Left = 360
    Top = 264
  end
  object MemTable: TRALDBFDMemTable
    FieldOptions.BlobDisplayValue = dvFullText
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    RALConnection = RALDBConnection1
    ParamCheck = True
    Params = <>
    Storage = RALStorageBINLink1
    UpdateMode = upWhereAll
    UpdateTable = 'clientes'
    Left = 312
    Top = 264
  end
end
