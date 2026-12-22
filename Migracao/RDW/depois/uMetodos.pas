unit uMetodos;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  RALRequest,
  RALResponse,
  RALTypes,
  RALServer;

type

  { TDMMetodos }

  TDMMetodos = class(TDataModule)
    Eventos: TRALModuleRoutes;
    procedure EventosEventsolaReplyEvent(ARequest: TRALRequest; AResponse: TRALResponse);
public
  procedure CriarRotasEventos(AServidor: TRALServer);
  end;

var
  DMMetodos: TDMMetodos;

implementation

{$R *.lfm}

{ TDMMetodos }

procedure TDMMetodos.EventosEventsolaReplyEvent(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.ResponseText := '{"mensagem":"Ola, ' + ARequest.Params.Get['nome'].AsString + '"}';
end;

procedure TDMMetodos.CriarRotasEventos(AServidor: TRALServer);
begin
  Eventos := TRALModuleRoutes.Create(Self);
  Eventos.Server := AServidor;
  Eventos.CreateRoute('ola', {$IFDEF FPC_OBJFPC}@{$ENDIF}EventosEventsolaReplyEvent);
end;

initialization
  RegisterClass(TDMMetodos);

end.
