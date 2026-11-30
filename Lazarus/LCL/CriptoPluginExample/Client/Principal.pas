unit Principal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls,

  RALClient, RALfpHTTPClient, RALResponse, RALParams, RALTypes, RALMIMETypes;

type
  TfPrincipal = class(TForm)
    Edit1: TEdit;
    Button1: TButton;
    Button2: TButton;
    Memo1: TMemo;
    // 1. The client component: the engine, the address and the cipher are set
    // in the .lfm (CriptoOptions: CriptType and Key, the same key as the server).
    cliente: TRALClient;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    procedure Send(ACipher: TRALCriptoType);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$R *.lfm}

procedure TfPrincipal.Send(ACipher: TRALCriptoType);
var
  Response: TRALResponse;
begin
  // 2. With a cipher the body goes out encrypted and the answer is decrypted
  // before you read it; crNone sends the body in clear
  cliente.CriptoOptions.CriptType := ACipher;
  cliente.Request.Params.ClearParams(rpkBODY);
  cliente.Request.AddBody(StringRAL(Edit1.Text), rctTEXTPLAIN);
  Response := nil;
  cliente.Post('/echo', Response);
  try
    // 3. The status and the text, as with any client
    Memo1.Lines.Add(IntToStr(Response.StatusCode) + ' ' + string(Response.ResponseText));
  finally
    Response.Free;
  end;
end;

procedure TfPrincipal.Button1Click(Sender: TObject);
begin
  Send(crAES256);
end;

procedure TfPrincipal.Button2Click(Sender: TObject);
begin
  // the same call in clear: the server's plugin refuses it
  Send(crNone);
end;

end.
