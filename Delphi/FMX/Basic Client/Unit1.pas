unit Unit1;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms, FMX.Memo.Types, FMX.ScrollBox, FMX.Memo, FMX.StdCtrls,
  FMX.Controls.Presentation, FMX.Edit, FMX.Controls, FMX.Types,

  RALClient, RALIndyClient, RALResponse;

type
  TForm1 = class(TForm)
    Edit1: TEdit;
    Button1: TButton;
    Memo1: TMemo;
    // 1. The client component: the engine (EngineType = 'Indy') is set in the
    // .fmx; the address to call is typed in Edit1.
    RALClient1: TRALClient;
    procedure Button1Click(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.fmx}

procedure TForm1.Button1Click(Sender: TObject);
var
  AResp: TRALResponse;
begin
  Memo1.Lines.Clear;

  // 2. Ask the server: Get fills AResp with the answer
  AResp := nil;
  RALClient1.Get(Edit1.Text, AResp);
  try
    // 3. Read the status and the text of the answer
    Memo1.Lines.Append('StatusCode: ' + AResp.StatusCode.ToString);
    Memo1.Lines.Append(AResp.ResponseText);
  finally
    // 4. RALClient creates the TRALResponse but does not own it,
    // so we need to free it ourselves.
    AResp.Free;
  end;
end;

end.
