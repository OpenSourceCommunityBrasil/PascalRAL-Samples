program RALURIParams;

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes,
  RALServer, RALRequest, RALResponse, RALRoutes, RALTypes, RALConsts, RALMIMETypes,
  {$IFDEF FPC}RALfpHTTPServer{$ELSE}RALIndyServer{$ENDIF};

// URI params: the parts of the path after a route (/uri/1/2/3) as params.
// The basics of a server are in ConsoleApplication.

type
  TRALApplication = class(TComponent)
  private
    FServer: TRALServer;
  protected
    procedure UriReply(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure AnyUriReply(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Run;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

constructor TRALApplication.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
end;

destructor TRALApplication.Destroy;
begin
  FreeAndNil(FServer);
  inherited Destroy;
end;

procedure TRALApplication.AnyUriReply(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, ARequest.Params.AsString, rctTEXTPLAIN);
end;

procedure TRALApplication.UriReply(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, ARequest.Params.AsString, rctTEXTPLAIN);
end;

procedure TRALApplication.Run;
begin
  // 1. this route takes any number of URI params after it
  FServer.CreateRoute('/uri', AnyUriReply).AllowURIParams := True;

  // 2. this one takes exactly the named params, :id1, :id2 and :id3
  FServer.CreateRoute('/uri/:id1/:id2/:id3', UriReply);

  FServer.Start;
  WriteLn('server running on port: ', FServer.Port);
  WriteLn('press ENTER to end application...');
  ReadLn;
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
