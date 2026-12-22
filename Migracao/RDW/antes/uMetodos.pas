unit uMetodos;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uDWDataModule, uRESTDWServerEvents, uDWAbout, uDWConsts,
  uDWJSONObject;

type

  { TDMMetodos }

  TDMMetodos = class(TServerMethodDataModule)
    Eventos: TDWServerEvents;
    procedure EventosEventsolaReplyEvent(var Params: TDWParams; var Result: string);
  end;

var
  DMMetodos: TDMMetodos;

implementation

{$R *.lfm}

{ TDMMetodos }

procedure TDMMetodos.EventosEventsolaReplyEvent(var Params: TDWParams; var Result: string);
begin
  Result := '{"mensagem":"Ola, ' + Params.ItemsString['nome'].AsString + '"}';
end;

initialization
  RegisterClass(TDMMetodos);

end.
