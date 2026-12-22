unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  uMetodos, RALIndyServer;

type

  { TFormPrincipal }

  TFormPrincipal = class(TForm)
    BtnLigar: TButton;
    Servidor: TRALIndyServer;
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
  // 1. (feito à mão, o migrador avisa no relatório) no RDW o servidor criava o
  //    DataModule sozinho (ServerMethodClass); no RAL o código o cria e liga as rotas
  DMMetodos := TDMMetodos.Create(Self);
  DMMetodos.CriarRotasEventos(Servidor);
end;

procedure TFormPrincipal.BtnLigarClick(Sender: TObject);
begin
  Servidor.Active := not Servidor.Active;
end;

end.
