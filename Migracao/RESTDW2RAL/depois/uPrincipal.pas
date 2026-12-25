unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  RALServer, RALIndyServer, uMetodos;

type

  { TFormPrincipal }

  TFormPrincipal = class(TForm)
    BtnLigar: TButton;
    Servidor: TRALIndyServer;
    procedure BtnLigarClick(Sender: TObject);
  public
    procedure Loaded; override;
    procedure RALMigRDWLoaded;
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

procedure TFormPrincipal.Loaded;
begin
  inherited Loaded;
  RALMigRDWLoaded;
end;

{ what the REST DataWare components had in the form and RAL has in code }
procedure TFormPrincipal.RALMigRDWLoaded;
begin
  TDMMetodos.LigarAoServidor(Servidor);
end;

end.
