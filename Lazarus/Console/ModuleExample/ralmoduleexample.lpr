program ralmoduleexample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALServer, RALRoutes, RALRequest, RALResponse, RALTypes, RALConsts, RALMIMETypes,
  RALParams,
  {$IFDEF FPC}
  RALfpHTTPServer;
  {$ELSE}
  RALIndyServer;
  {$ENDIF}

// Your own module: a class that brings its routes, its own request/response/route
// types and what runs around them (before each route, on an error). The basics of a server are in ConsoleApplication.
// Guide: wiki criar-modulo.

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  // the module's response: an Answer that only its routes have
  TGreetingResponse = class(TRALModuleResponse)
  public
    procedure Answer(const AName: StringRAL; ATimes: Integer); overload;
  end;

  TGreetingOnReply = procedure(ARequest: TRALModuleRequest;
    AResponse: TGreetingResponse) of object;

  // the module's route: one value per route and the typed handler
  TGreetingRoute = class(TRALRoute)
  private
    FOnGreeting: TGreetingOnReply;
    FTimes: Integer;
  public
    property OnGreeting: TGreetingOnReply read FOnGreeting write FOnGreeting;
    property Times: Integer read FTimes write FTimes;
  end;

  TGreetingModule = class(TRALModuleRoutes)
  private
    procedure Failure(ARequest: TRALModuleRequest; AResponse: TGreetingResponse);
    procedure Hello(ARequest: TRALModuleRequest; AResponse: TGreetingResponse);
  protected
    procedure ExecuteContext(ARoute: TRALRoute; ARequest: TRALModuleRequest;
      AResponse: TRALModuleResponse); override;
    function HandleException(ARequest: TRALRequest; AResponse: TRALResponse;
      AException: Exception): boolean; override;
    class function ResponseClass: TRALModuleResponseClass; override;
    class function RouteClass: TRALRouteClass; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure BeforeExecute(ARequest: TRALRequest; AResponse: TRALResponse); override;
  end;

procedure TGreetingResponse.Answer(const AName: StringRAL; ATimes: Integer);
var
  Text: StringRAL;
  I: Integer;
begin
  Text := '';
  for I := 1 to ATimes do
    Text := Text + 'ola ' + AName + ' ';
  Answer(HTTP_OK, Trim(Text), rctTEXTPLAIN); // the inherited overload
end;

constructor TGreetingModule.Create(AOwner: TComponent);
var
  Route: TGreetingRoute;
begin
  inherited Create(AOwner);
  // 1. NewRoute makes a route of the module's class, with no handler: the module
  // sets its own
  Route := TGreetingRoute(NewRoute('ola/:nome', 'Cumprimenta'));
  Route.Times := 2;
  Route.OnGreeting := Hello;
  Route.AllowedMethods := [amGET];
  Route := TGreetingRoute(NewRoute('falha', 'Mostra o erro proprio do modulo'));
  Route.OnGreeting := Failure;
end;

class function TGreetingModule.RouteClass: TRALRouteClass;
begin
  Result := TGreetingRoute;
end;

class function TGreetingModule.ResponseClass: TRALModuleResponseClass;
begin
  Result := TGreetingResponse;
end;

procedure TGreetingModule.ExecuteContext(ARoute: TRALRoute;
  ARequest: TRALModuleRequest; AResponse: TRALModuleResponse);
begin
  // 2. the module calls the typed handler with the module's request and response
  if (ARoute is TGreetingRoute) and Assigned(TGreetingRoute(ARoute).OnGreeting) then
    TGreetingRoute(ARoute).OnGreeting(ARequest, TGreetingResponse(AResponse))
  else
    inherited; // no handler: 404
end;

procedure TGreetingModule.BeforeExecute(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  inherited;
  // 3. runs before every route of the module, after the plugins
  AResponse.AddHeader('X-Modulo', 'saudacao');
end;

function TGreetingModule.HandleException(ARequest: TRALRequest;
  AResponse: TRALResponse; AException: Exception): boolean;
begin
  // 4. True: the module answered, so the server does not answer 500
  Result := True;
  AResponse.Answer(422, '{"erro":"' + StringRAL(AException.Message) + '"}',
    rctAPPLICATIONJSON);
end;

procedure TGreetingModule.Hello(ARequest: TRALModuleRequest;
  AResponse: TGreetingResponse);
begin
  AResponse.Answer(ARequest.ParamByName('nome').AsString,
    TGreetingRoute(ARequest.Route).Times);
end;

procedure TGreetingModule.Failure(ARequest: TRALModuleRequest;
  AResponse: TGreetingResponse);
begin
  raise Exception.Create('falha de proposito');
end;

var
  Server: TServer;
  Module: TGreetingModule;
begin
  Server := TServer.Create(nil);
  Module := TGreetingModule.Create(nil);
  try
    Server.Port := 8000;
    Module.Domain := '/saudacao';
    Module.Server := Server;
    Server.Active := True;
    WriteLn('http://localhost:8000/saudacao/ola/ana');
    WriteLn('http://localhost:8000/saudacao/falha');
    WriteLn('Enter to stop...');
    ReadLn;
    Server.Active := False;
  finally
    Module.Free;
    Server.Free;
  end;
end.
