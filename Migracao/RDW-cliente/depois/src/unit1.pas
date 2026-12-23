unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  RALAuthentication,
  RALClient,
  RALResponse,
  RALTypes,
  RALParams;

type

  { TDMCliente }

  TDMCliente = class(TDataModule)
    RESTDWIdClientPooler1: TRALClient;
  private

  public
    Servidor: string;
    Saida: TStrings;
    procedure Evento;
    procedure SemEspera;
published
  RESTDWIdClientPooler1Auth: TRALClientBasicAuth;
  end;

var
  DMCliente: TDMCliente;

implementation

{$R *.lfm}

{ TDMCliente }

procedure TDMCliente.Evento;
var vRALResposta: TRALResponse;
  
  vErrorMessage, vNativeResult: string;
begin
  vRALResposta := nil;
  try
  RESTDWIdClientPooler1.BaseURL.Text := 'http://' + Servidor + ':' + IntToStr(8082);
  
  {$IFDEF RALMIG_RDW}
RESTDWIdClientPooler1.WelcomeMessage := 'ola';
{$ENDIF}
  RESTDWIdClientPooler1.Request.Params.ClearParams(rpkBODY);
  RESTDWIdClientPooler1.Request.Params.AddParam('nome', Servidor, rpkBODY);
  RESTDWIdClientPooler1.Request.Params.AddParam('extra', IntToStr( 41), rpkBODY);
  
  begin
  FreeAndNil(vRALResposta);
  RESTDWIdClientPooler1.Post('ola', vRALResposta);
  vErrorMessage := '';
  if vRALResposta.TransportError <> rteNone then
    vErrorMessage := 'connection failed (' + IntToStr(Ord(vRALResposta.TransportError)) + ')'
  else if (vRALResposta.StatusCode < 200) or (vRALResposta.StatusCode >= 300) then
    vErrorMessage := IntToStr(vRALResposta.StatusCode) + ' ' + vRALResposta.ResponseText;
  vNativeResult := vRALResposta.ResponseText;
end;
  if vErrorMessage = '' then
  begin
    if True then
    begin
      if vRALResposta.Params.Get['quando'] <> nil then
        Saida.Add(vRALResposta.Params.Get['quando'].AsString + ' ' +
          IntToStr(vRALResposta.Params.Get['n'].AsInteger));
    end
    else
      Saida.Add(vNativeResult);
  end
  else
    Saida.Add(vErrorMessage);
  
finally
    FreeAndNil(vRALResposta);
  end;
end;

procedure TDMCliente.SemEspera;
var
  
  vErrorMessage: string;
begin
  
  begin
  vErrorMessage := '';
  RESTDWIdClientPooler1.Post('ola');
end;
  if vErrorMessage <> '' then
    Saida.Add(vErrorMessage);
end;

end.
