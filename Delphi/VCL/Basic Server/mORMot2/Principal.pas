unit Principal;

interface

uses
  System.SysUtils, System.Classes,
  Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.WinXCtrls, Vcl.ExtCtrls,

  RALServer, RALRequest, RALResponse, RALConsts, RALMIMETypes, RALSynopseServer;

type
  TfPrincipal = class(TForm)
    lePort: TLabeledEdit;
    ToggleSwitch1: TToggleSwitch;
    lServerPath: TLabel;
    // 1. Drop an engine component on the form: this one is the mORMot2
    // server (see the .dfm); it holds the port and the routes.
    Server: TRALSynopseServer;
    procedure FormCreate(Sender: TObject);
    procedure ToggleSwitch1Click(Sender: TObject);
  private
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$R *.dfm}

procedure TfPrincipal.FormCreate(Sender: TObject);
begin
  // 2. Create a route: a name and the handler that answers it
  Server.CreateRoute('ping', Ping);
end;

procedure TfPrincipal.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 3. The handler fills the answer: status, text and content type
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TfPrincipal.ToggleSwitch1Click(Sender: TObject);
begin
  if ToggleSwitch1.State = tssOn then
  begin
    // 4. Set the port and start the server
    Server.Port := StrToIntDef(lePort.Text, 8000);
    Server.Start;
    lServerPath.Caption := 'http://localhost:' + IntToStr(Server.Port) + '/ping';
  end
  else
  begin
    // 5. Stop the server
    Server.Stop;
    lServerPath.Caption := 'Offline';
  end;

  // keep the switch honest when the server could not start (port in use)
  if Server.Active then
    ToggleSwitch1.State := tssOn
  else
    ToggleSwitch1.State := tssOff;
end;

end.
