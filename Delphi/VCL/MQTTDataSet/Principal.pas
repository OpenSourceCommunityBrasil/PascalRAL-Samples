/// MQTT messages in a grid (RAL 2.0, RALModuleMQTTPackage and RALModuleMQTTDBPackage):
/// a TRALMQTTDataSetLink adds a row to a dataset for each message the client receives.
/// 1. TRALMQTTClient: BrokerURL, Subscriptions (the filter) and Active (connects when
///    the form opens).
/// 2. A memory table with the fields Topic, Payload, QoS, Retain and Received (the link
///    fills those it finds), a data source and a grid.
/// 3. TRALMQTTDataSetLink: Client, DataSet and MaxRows (the oldest row goes past it).
/// The only code opens the table. Run MQTTBrokerExample, then this form, then
/// MQTTClientExample to see rows arrive.
/// Guide: https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt
unit Principal;

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

interface

uses
  {$IFDEF FPC}
  Classes, SysUtils, DB, BufDataset, Forms, Controls, DBGrids,
  {$ELSE}
  System.Classes, System.SysUtils, Data.DB, Vcl.Forms, Vcl.Controls, Vcl.DBGrids,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,
  {$ENDIF}
  RALMQTTClient, RALMQTTDataSetLink;

type
  {$IFDEF FPC}
  TMemTable = TBufDataset;
  {$ELSE}
  TMemTable = TFDMemTable;
  {$ENDIF}

  { TfPrincipal }
  TfPrincipal = class(TForm)
    Client1: TRALMQTTClient;
    Table1: TMemTable;
    DataSource1: TDataSource;
    Link1: TRALMQTTDataSetLink;
    DBGrid1: TDBGrid;
    procedure FormCreate(Sender: TObject);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}

procedure TfPrincipal.FormCreate(Sender: TObject);
begin
  // the link adds rows only to an open dataset
  Table1.CreateDataSet;
end;

end.
