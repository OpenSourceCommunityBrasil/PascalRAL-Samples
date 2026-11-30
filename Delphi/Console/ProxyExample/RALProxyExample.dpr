program RALProxyExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALProxyCore, RALProxyModule;

// A reverse proxy with PascalRAL (package RALModuleProxyPackage): a server in front
// shares /api among two servers behind it, takes one out of the round when it falls and
// keeps statistics. Everything is in one process: servers A and B on ports 8101 and
// 8102, the proxy on 8100, and a client that asks. The basics of a server are in
// ConsoleApplication.

type
  /// A server behind the proxy: it answers who it is.
  TBackend = class
  private
    FName: string;
    FServer: TRALServer;
    procedure Who(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Health(ARequest: TRALRequest; AResponse: TRALResponse);
  public
    constructor Create(const AName: string; APort: Integer);
    destructor Destroy; override;
  end;

constructor TBackend.Create(const AName: string; APort: Integer);
begin
  inherited Create;
  FName := AName;
  FServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  FServer.Port := APort;
  FServer.CreateRoute('who', Who).Allow([amGET]);
  FServer.CreateRoute('health', Health).Allow([amGET]);
  FServer.Active := True;
end;

destructor TBackend.Destroy;
begin
  FServer.Active := False;
  FServer.Free;
  inherited Destroy;
end;

procedure TBackend.Who(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, StringRAL('server ' + FName), rctTEXTPLAIN);
end;

procedure TBackend.Health(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'ok', rctTEXTPLAIN);
end;

procedure Ask(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
begin
  AClient.Get(StringRAL(APath), vResp);
  try
    WriteLn('GET ' + APath + ' -> ' + IntToStr(vResp.StatusCode) + ' ' +
      string(vResp.ResponseText));
  finally
    vResp.Free;
  end;
end;

var
  FA, FB: TBackend;
  FFront: TRALServer;
  FGroup: TRALUpstream;
  FProxy: TRALProxyModule;
  FClient: TRALClient;
  FCall: Integer;
begin
  FA := TBackend.Create('A', 8101);
  FB := TBackend.Create('B', 8102);
  FFront := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  FGroup := TRALUpstream.Create(nil);
  FProxy := TRALProxyModule.Create(nil);
  FClient := TRALClient.Create(nil);
  try
    // 1. the upstream: the servers behind the proxy and how one is picked
    FGroup.Name := 'api';
    FGroup.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    FGroup.Servers.AddServer('http://127.0.0.1:8101');
    FGroup.Servers.AddServer('http://127.0.0.1:8102');
    FGroup.Policy := lpRoundRobin;
    // 2. active health check: a server that does not answer /health leaves the round
    FGroup.HealthCheck.Enabled := True;
    FGroup.HealthCheck.Path := '/health';
    FGroup.HealthCheck.Interval := 500;
    FGroup.ConnectTimeout := 1000;

    // 3. the proxy: /api goes to the upstream, without the prefix (/api/who -> /who)
    FProxy.Rules.AddRule('/api', FGroup).StripPrefix := True;
    // 4. statistics, as JSON (add ?format=prometheus for Prometheus)
    FProxy.StatsPath := '/proxy/stats';
    FProxy.Server := FFront;
    FFront.Port := 8100;
    FFront.Active := True;

    FClient.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    FClient.BaseURL.Text := 'http://127.0.0.1:8100';
    for FCall := 1 to 4 do
      Ask(FClient, '/api/who');

    WriteLn('stopping B...');
    FreeAndNil(FB);
    Sleep(1500);
    for FCall := 1 to 2 do
      Ask(FClient, '/api/who');
    Ask(FClient, '/proxy/stats');
    FFront.Active := False;
  finally
    FClient.Free;
    FProxy.Free;
    FGroup.Free;
    FFront.Free;
    FB.Free;
    FA.Free;
  end;
end.
