unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  uRESTDWIdBase, uRESTDWServerEvents, uRESTDWBase, uRESTDWConsts;

type

  { TDMCliente }

  TDMCliente = class(TDataModule)
    RESTDWClientEvents1: TRESTDWClientEvents;
    RESTDWIdClientPooler1: TRESTDWIdClientPooler;
  private

  public
    Servidor: string;
    Saida: TStrings;
    procedure Evento;
    procedure SemEspera;
  end;

var
  DMCliente: TDMCliente;

implementation

{$R *.lfm}

{ TDMCliente }

procedure TDMCliente.Evento;
var
  dwParams: TRESTDWParams;
  vErrorMessage, vNativeResult: string;
begin
  RESTDWIdClientPooler1.Host := Servidor;
  RESTDWIdClientPooler1.Port := 8082;
  RESTDWIdClientPooler1.WelcomeMessage := 'ola';
  RESTDWClientEvents1.CreateDWParams('ola', dwParams);
  dwParams.ItemsString['nome'].AsString := Servidor;
  dwParams.ItemsString['extra'].AsInteger := 41;
  dwParams.ItemsString['temp'].Clear;
  RESTDWClientEvents1.SendEvent('ola', dwParams, vErrorMessage, vNativeResult);
  if vErrorMessage = '' then
  begin
    if RESTDWIdClientPooler1.BinaryRequest then
    begin
      if dwParams.ItemsString['quando'] <> nil then
        Saida.Add(dwParams.ItemsString['quando'].AsString + ' ' +
          IntToStr(dwParams.ItemsString['n'].AsInteger));
    end
    else
      Saida.Add(vNativeResult);
  end
  else
    Saida.Add(vErrorMessage);
  dwParams.Free;
end;

procedure TDMCliente.SemEspera;
var
  dwParams: TRESTDWParams;
  vErrorMessage: string;
begin
  dwParams := nil;
  RESTDWClientEvents1.SendEvent('ola', dwParams, vErrorMessage, sePOST, True);
  if vErrorMessage <> '' then
    Saida.Add(vErrorMessage);
end;

end.
