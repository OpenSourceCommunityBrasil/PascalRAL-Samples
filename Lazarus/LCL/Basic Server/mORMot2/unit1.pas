unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, StdCtrls,
  RALRequest, RALResponse, RALConsts, RALMIMETypes, RALSynopseServer;

type

  { TForm1 }

  TForm1 = class(TForm)
    // 1. Drop an engine component on the form: this one is the mORMot2
    // server (see the .lfm); it holds the port and the routes.
    server: TRALSynopseServer;
    lblStatus: TLabel;
    ToggleBox1: TToggleBox;
    procedure FormCreate(Sender: TObject);
    procedure PingReply(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure ToggleBox1Change(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  // 2. Create a route: a name and the handler that answers it
  server.CreateRoute('ping', @PingReply);
end;

procedure TForm1.PingReply(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 3. The handler fills the answer: status, text and content type
  AResponse.Answer(HTTP_OK, 'pong', rctTEXTPLAIN);
end;

procedure TForm1.ToggleBox1Change(Sender: TObject);
begin
  if ToggleBox1.Checked then
  begin
    // 4. Start the server (the port is the Port property of the component)
    server.Start;
    ToggleBox1.Caption := 'Desligar';
    lblStatus.Caption := 'ouvindo em http://localhost:' + IntToStr(server.Port) + '/ping';
  end
  else
  begin
    // 5. Stop the server
    server.Stop;
    ToggleBox1.Caption := 'Ligar';
    lblStatus.Caption := 'parado';
  end;
end;

end.
