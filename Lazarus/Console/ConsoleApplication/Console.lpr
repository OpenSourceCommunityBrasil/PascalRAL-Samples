program Console;

{ The basics of a server: an engine, a route, a handler, Start. Every other
  example takes this as given and shows only its own feature. }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  // 1. the engine is the unit you pick: it is what listens on the port
  //    (Indy on Delphi, fpHTTP on Lazarus; any other engine works the same)
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALServer, RALRequest, RALResponse, RALConsts, RALMIMETypes;

type
  { the application: it owns the server and holds the handlers }
  TRALApplication = class(TComponent)
  private
    FServer: TRALServer;
  protected
    procedure Teste(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Ping(ARequest: TRALRequest; AResponse: TRALResponse);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Run;
  end;

constructor TRALApplication.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // 2. create the server of that engine
  FServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
end;

destructor TRALApplication.Destroy;
begin
  FServer.Free;
  inherited Destroy;
end;

// 4. a handler gets the request and fills the response
procedure TRALApplication.Teste(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'RALTeste', rctTEXTPLAIN);
end;

procedure TRALApplication.Ping(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // everything the client sent (headers, query, body) is in Params
  AResponse.Answer(HTTP_OK, ARequest.Params.AsString, rctTEXTPLAIN);
end;

procedure TRALApplication.Run;
begin
  // 3. a route links a path to a handler
  FServer.CreateRoute('teste', Teste);
  FServer.CreateRoute('ping', Ping);

  // 5. start listening (port 8000 unless Port is changed)
  FServer.Start;
  WriteLn('server running on port ', FServer.Port);
  WriteLn('press ENTER to end application...');
  ReadLn;
  FServer.Stop;
end;

var
  Application: TRALApplication;

begin
  Application := TRALApplication.Create(nil);
  try
    Application.Run;
  finally
    Application.Free;
  end;
end.
