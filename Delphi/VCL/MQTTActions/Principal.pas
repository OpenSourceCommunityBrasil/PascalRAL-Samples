/// MQTT client actions (RAL 2.0, RALModuleMQTTPackage): the client, the actions and the
/// buttons are all wired in the designer; this unit has no code of its own.
/// 1. TRALMQTTClient: BrokerURL, Subscriptions (the item's MessagesControl is the memo)
///    and Publications (the messages the buttons send).
/// 2. TRALMQTTConnect, TRALMQTTDisconnect and TRALMQTTPublish: Client points to the
///    client; TRALMQTTPublish.Publication names an item of Publications. The actions
///    enable and disable themselves by the state of the connection.
/// Run MQTTBrokerExample first (or change BrokerURL).
/// Guide: https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-mqtt
unit Principal;

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

interface

uses
  {$IFDEF FPC}
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ActnList,
  {$ELSE}
  System.Classes, System.SysUtils, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  System.Actions, Vcl.ActnList,
  {$ENDIF}
  RALMQTTClient, RALMQTTActions;

type
  { TfPrincipal }
  TfPrincipal = class(TForm)
    Client1: TRALMQTTClient;
    ActionList1: TActionList;
    actConectar: TRALMQTTConnect;
    actDesconectar: TRALMQTTDisconnect;
    actLigar: TRALMQTTPublish;
    actDesligar: TRALMQTTPublish;
    pnlTopo: TPanel;
    btnConectar: TButton;
    btnDesconectar: TButton;
    btnLigar: TButton;
    btnDesligar: TButton;
    mMensagens: TMemo;
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}

end.
