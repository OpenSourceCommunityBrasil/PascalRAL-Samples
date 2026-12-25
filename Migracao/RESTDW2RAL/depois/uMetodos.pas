unit uMetodos;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  RALServer,
  RALTypes,
  RALRequest,
  RALResponse;

type

  { TDMMetodos }

  TDMMetodos = class(TDataModule)
    Eventos: TRALModuleRoutes;
    procedure EventosEventsolaReplyEvent(ARequest: TRALRequest; AResponse: TRALResponse);
  public
    class procedure CriarRotasEventos(AServidor: TRALServer; const APrefixos: string = '/');
    class procedure LigarAoServidor(AServidor: TRALServer; const APrefixos: string = '/');
  end;

var
  DMMetodos: TDMMetodos;

implementation

uses
  RALMigRDW;

{$R *.lfm}

{ TDMMetodos }

procedure TDMMetodos.EventosEventsolaReplyEvent(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.ResponseText := 'Ola, ' + ARequest.Params.Get['nome'].AsString;
end;

class procedure TDMMetodos.CriarRotasEventos(AServidor: TRALServer; const APrefixos: string);
var
  vRotas: TRALMigRDWRoutes;
begin
  vRotas := RALMigRDWLink(AServidor, Self, 'Eventos', '', APrefixos);
  vRotas.AddEvent('ola', 'EventosEventsolaReplyEvent', ['nome']);
end;

class procedure TDMMetodos.LigarAoServidor(AServidor: TRALServer; const APrefixos: string);
begin
  CriarRotasEventos(AServidor, APrefixos);
end;

initialization
  // o servidor acha o DataModule pelo nome da classe
  RegisterClass(TDMMetodos);

end.
