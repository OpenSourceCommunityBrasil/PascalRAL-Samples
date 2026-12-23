program ralwebmoduleexample;

{$mode objfpc}{$H+}

// Um servidor RAL dentro de um programa que ja recebe os pedidos pelo fcl-web.
// Aqui o programa e o servidor HTTP do fcl-web; trocando fpHTTPApp por fpCGI, o mesmo
// modulo vira um CGI.

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, fpHTTPApp, HTTPDefs, fpHTTP, fpWeb,
  RALServer, RALRequest, RALResponse, RALTypes, RALMIMETypes, RALWebModuleServer;

type

  { TModulo }

  TModulo = class(TCustomFPWebModule)
  public
    procedure HandleRequest(ARequest: TRequest; AResponse: TResponse); override;
  end;

  { TRotas }

  TRotas = class
  public
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

var
  Rotas: TRotas;
  Servidor: TRALWebModuleServer;

{ TModulo }

procedure TModulo.HandleRequest(ARequest: TRequest; AResponse: TResponse);
begin
  // 4. O modulo web recebe o pedido e o entrega ao servidor do RAL
  Servidor.HandleWebRequest(ARequest, AResponse);
end;

{ TRotas }

procedure TRotas.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(200, 'pong', rctTEXTPLAIN);
end;

begin
  Rotas := TRotas.Create;
  // 1. O servidor nao abre porta: quem escuta e o programa
  Servidor := TRALWebModuleServer.Create(nil);
  try
    // 2. As rotas sao as de qualquer motor
    Servidor.CreateRoute('ping', @Rotas.Ping);
    // 3. Active liga os plugins
    Servidor.Active := True;
    RegisterHTTPModule('', TModulo, True);
    Application.Port := 8080;
    Application.Threaded := True;
    Application.Initialize;
    Writeln('http://localhost:8080/ping');
    Application.Run;
  finally
    Servidor.Free;
    Rotas.Free;
  end;
end.
