unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  RALAuthentication,
  RALClient,
  RALIndyClient,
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

uses
  RALMigRDWJSON;

{$R *.lfm}

{ TDMCliente }

procedure TDMCliente.Evento;
var
  vRALResposta: TRALResponse;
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
  RDWSendEvent(RESTDWIdClientPooler1, 'ola', vRALResposta, vErrorMessage, vNativeResult);
  if vErrorMessage = '' then
  begin
    if True then
    begin
      if RDWParam(vRALResposta, 'quando') <> nil then
        Saida.Add(RDWParam(vRALResposta, 'quando').AsString + ' ' +
          IntToStr(RDWParam(vRALResposta, 'n').AsInteger));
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
    RDWSendEventAsync(RESTDWIdClientPooler1, 'ola');
  end;
  if vErrorMessage <> '' then
    Saida.Add(vErrorMessage);
end;

end.
