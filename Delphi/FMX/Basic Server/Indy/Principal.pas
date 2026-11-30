unit Principal;

interface

uses
  System.SysUtils, System.Classes, System.UITypes,
  FMX.Forms, FMX.Controls, FMX.Types, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Edit,

  RALServer, RALRequest, RALResponse, RALConsts, RALMIMETypes, RALIndyServer;

type
  TForm1 = class(TForm)
    Edit1: TEdit;
    Label1: TLabel;
    Switch1: TSwitch;
    lServerInfo: TLabel;
    // 1. Drop an engine component on the form: this one is the Indy server
    // (see the .fmx); it holds the port and the routes.
    RALIndyServer1: TRALIndyServer;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Switch1Switch(Sender: TObject);
  private
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

var
  Form1: TForm1;

implementation

{$R *.fmx}

procedure TForm1.FormCreate(Sender: TObject);
begin
  // 2. Create a route: a name and the handler that answers it
  RALIndyServer1.CreateRoute('ping', Ping);
end;

procedure TForm1.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 3. The handler fills the answer: status, text and content type
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TForm1.Switch1Switch(Sender: TObject);
begin
  if Switch1.IsChecked then
  begin
    // 4. Set the port and start the server
    RALIndyServer1.Port := StrToIntDef(Edit1.Text, 8000);
    RALIndyServer1.Start;
    lServerInfo.Text := 'http://localhost:' + IntToStr(RALIndyServer1.Port) + '/ping';
  end
  else
  begin
    // 5. Stop the server
    RALIndyServer1.Stop;
    lServerInfo.Text := 'Offline';
  end;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // stop the server before closing the application to prevent socket errors
  RALIndyServer1.Stop;
end;

end.
