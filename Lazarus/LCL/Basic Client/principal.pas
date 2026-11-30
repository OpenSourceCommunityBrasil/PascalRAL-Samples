unit Principal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Dialogs, StdCtrls,
  RALClient, RALTypes, RALfpHTTPClient, RALAuthentication, RALResponse;

type
  TfPrincipal = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    cliente: TRALClient;
    basic: TRALClientBasicAuth;
    lInfo: TLabel;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    BASEURL: string;
    procedure Call(const ARoute: string);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$R *.lfm}

procedure TfPrincipal.Call(const ARoute: string);
var
  Response: TRALResponse;
  // this is needed by the client to provide the answer object
begin
  Response := nil;
  cliente.Get(ARoute, Response);
  try
    if Response.StatusCode = 200 then
      ShowMessage(Response.ResponseText)
    else
      ShowMessage(IntToStr(Response.StatusCode) + ' ' + Response.ResponseText);
  finally
    // RALClient creates the RALResponse but does not own it,
    // so we need to dispose it ourselves.
    Response.Free;
  end;
end;

procedure TfPrincipal.Button1Click(Sender: TObject);
begin
  cliente.BaseURL.Text := BASEURL;
  cliente.Request.AddHeader('nome', 'fernando_teste');
  Call('/clientes');
end;

procedure TfPrincipal.Button2Click(Sender: TObject);
begin
  cliente.BaseURL.Text := BASEURL;
  Call('/ping');
end;

procedure TfPrincipal.Button3Click(Sender: TObject);
begin
  cliente.BaseURL.Text := BASEURL;
  Call('/test');
end;

procedure TfPrincipal.Button4Click(Sender: TObject);
begin
  // we'll force an error here: this becomes http://localhost:8000/test/test,
  // which does not exist in the server, so it answers a 404 page
  cliente.BaseURL.Text := BASEURL + '/test';
  Call('/test');
end;

procedure TfPrincipal.FormCreate(Sender: TObject);
begin
  BASEURL := 'http://localhost:8000';
end;

end.
