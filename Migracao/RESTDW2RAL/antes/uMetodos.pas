unit uMetodos;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, RALRESTDWServerEvents, RALRESTDWParams, RALRESTDWTypes;

type

  { TDMMetodos }

  TDMMetodos = class(TDataModule)
    Eventos: TRALRESTDWServerEvents;
    procedure EventosEventsolaReplyEvent(var AParams: TRALRESTDWParams;
      const AResult: TStringList);
  end;

var
  DMMetodos: TDMMetodos;

implementation

{$R *.lfm}

{ TDMMetodos }

procedure TDMMetodos.EventosEventsolaReplyEvent(var AParams: TRALRESTDWParams;
  const AResult: TStringList);
begin
  AResult.Text := 'Ola, ' + AParams.ItemsString['nome'].AsString;
end;

initialization
  // o servidor acha o DataModule pelo nome da classe
  RegisterClass(TDMMetodos);

end.
