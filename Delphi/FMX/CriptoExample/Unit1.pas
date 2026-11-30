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
    Label4: TLabel;
    FlowPanel2: TFlowLayout;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Label5: TLabel;
    FlowPanel3: TFlowLayout;
    Button7: TButton;
    Button8: TButton;
    Memo1: TMemo;
    procedure EncryptClick(Sender: TObject);
    procedure DecryptClick(Sender: TObject);
    procedure EncodeClick(Sender: TObject);
    procedure DecodeClick(Sender: TObject);
  end;

var
  Form1: TForm1;

implementation

{$R *.fmx}

procedure TForm1.EncryptClick(Sender: TObject);
begin
  // 1. the Tag of the button is the cipher (TRALCriptoType: crAES128 = 1,
  //    crAES192 = 2, crAES256 = 3); the key is Edit2
  // 2. Encrypt answers base64 text (IV + data + HMAC), so any text fits in the Memo
  Memo1.Text := string(TRALHashes.Encrypt(StringRAL(Edit1.Text), StringRAL(Edit2.Text),
    TRALCriptoType(TButton(Sender).Tag)));
end;

procedure TForm1.DecryptClick(Sender: TObject);
begin
  // 3. Decrypt takes what Encrypt made (paste it in the text box); a wrong key
  //    or an altered text fails the HMAC check and raises
  Memo1.Text := string(TRALHashes.Decrypt(StringRAL(Edit1.Text), StringRAL(Edit2.Text),
    TRALCriptoType(TButton(Sender).Tag)));
end;

procedure TForm1.EncodeClick(Sender: TObject);
begin
  // 4. base64 is only an encoding: no key, no secrecy
  Memo1.Text := string(TRALHashes.toBase64(StringRAL(Edit1.Text)));
end;

procedure TForm1.DecodeClick(Sender: TObject);
begin
  Memo1.Text := string(TRALHashes.fromBase64(StringRAL(Edit1.Text)));
end;

end.
