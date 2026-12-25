unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  RALServer, RALIndyServer, RALRESTDWModule, uMetodos;

type

  { TFormPrincipal }

  TFormPrincipal = class(TForm)
    BtnLigar: TButton;
    Modulo: TRALRESTDWModule;
    Servidor: TRALIndyServer;
    procedure BtnLigarClick(Sender: TObject);
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.lfm}

{ TFormPrincipal }

procedure TFormPrincipal.BtnLigarClick(Sender: TObject);
begin
  Servidor.Active := not Servidor.Active;
end;

end.
