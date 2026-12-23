unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  uMetodos, RALCORS, RALIndyServer;

type

  { TFormPrincipal }

  TFormPrincipal = class(TForm)
    BtnLigar: TButton;
    Servidor: TRALIndyServer;
    RALCORSPlugin1: TRALCORSPlugin;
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
  TDMMetodos.LigarAoServidor(Servidor);
end;

procedure TFormPrincipal.BtnLigarClick(Sender: TObject);
begin
  Servidor.Active := not Servidor.Active;
end;

end.
