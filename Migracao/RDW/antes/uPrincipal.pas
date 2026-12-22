unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  uRESTDWBase, uMetodos;

type

  { TFormPrincipal }

  TFormPrincipal = class(TForm)
    BtnLigar: TButton;
    Servidor: TRESTServicePooler;
    procedure BtnLigarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.lfm}

{ TFormPrincipal }

procedure TFormPrincipal.FormCreate(Sender: TObject);
begin
  Servidor.ServerMethodClass := TDMMetodos;
end;

procedure TFormPrincipal.BtnLigarClick(Sender: TObject);
begin
  Servidor.Active := not Servidor.Active;
end;

end.
