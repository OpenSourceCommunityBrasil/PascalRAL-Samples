unit Unit1;

interface

uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, FMX.Forms,
  FMX.StdCtrls, FMX.Memo.Types, FMX.ScrollBox, FMX.Memo, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Edit,
  RALTypes, RALHashes;

type
  TForm1 = class(TForm)
    Label1: TLabel;
    Edit1: TEdit;
    Label2: TLabel;
    Edit2: TEdit;
    Label3: TLabel;
    FlowPanel1: TFlowLayout;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Memo1: TMemo;
    procedure HashClick(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.fmx}

procedure TForm1.HashClick(Sender: TObject);
begin
  // 1. the text and the key come from the two edit boxes
  // 2. the Tag of each button is its algorithm (THashType, in the order of the
  //    buttons): GetHash computes the HMAC and answers it as base64 text
  Memo1.Text := string(TRALHashes.GetHash(StringRAL(Edit1.Text), StringRAL(Edit2.Text),
    THashType(TButton(Sender).Tag)));
end;

end.
