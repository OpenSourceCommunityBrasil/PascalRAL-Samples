/// SOAP client action (RAL 2.0, RALModuleSOAPPackage): the client, its operation and the
/// button are wired in the designer; the only code is the event that shows the answer.
/// 1. TRALSOAPClient: BaseURL, ServicePath and Namespace say where the service is; Operations
///    has Somar with its Params (a, b) and Results (SomarResult); Security is the WS-Security
///    login of WSSecurityExample (alice, digest).
/// 2. TRALSOAPExecute: Client points to the client and Operation names the operation; the
///    button's Action is the action.
/// 3. OnSOAPResponse: Client1SOAPResponse writes the result into the memo.
/// Needs a service at BaseURL with the contract of WSSecurityExample (Somar, urn:calc, /calc).
/// Guide: https://github.com/OpenSourceCommunityBrasil/PascalRAL/wiki/cliente-soap
unit Principal;

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

interface

uses
  {$IFDEF FPC}
  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ActnList,
  RALfpHTTPClient,
  {$ELSE}
  System.Classes, System.SysUtils, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  System.Actions, Vcl.ActnList,
  RALIndyClient,
  {$ENDIF}
  RALXML, RALSOAPClient, RALSOAPActions;

type
  { TfPrincipal }
  TfPrincipal = class(TForm)
    Client1: TRALSOAPClient;
    ActionList1: TActionList;
    actSomar: TRALSOAPExecute;
    pnlTopo: TPanel;
    btnSomar: TButton;
    mResultado: TMemo;
    procedure Client1SOAPResponse(Sender: TObject; AOperation: TRALSOAPClientOperation;
      AResponse: TRALXMLDocument);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}

procedure TfPrincipal.Client1SOAPResponse(Sender: TObject; AOperation: TRALSOAPClientOperation;
  AResponse: TRALXMLDocument);
begin
  mResultado.Lines.Add(string(AOperation.Name) + ' = ' +
    string(AOperation.Results['SomarResult'].Value));
end;

end.
