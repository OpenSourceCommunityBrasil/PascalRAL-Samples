program ralServiceContainerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALTypes, RALConsts, RALMIMETypes, RALRequest, RALResponse, RALClient, RALInProc,
  RALServiceContainer;

// The service container with PascalRAL (package RALHostingContainerPackage), on the
// InProc engine (no port opened): it keeps which class makes each service and how long an
// instance lives. A "numbering" service is made once for the program (singleton); an
// "order desk" is made once per request and freed when the request ends.
// The basics of a server are in ConsoleApplication.

type
  INumbering = interface
    ['{4B0C1E6A-2D3F-4A5B-8C7D-9E0F1A2B3C4D}']
    function Next: Integer;
  end;

  IOrderDesk = interface
    ['{4B0C1E6A-2D3F-4A5B-8C7D-9E0F1A2B3C4E}']
    function Place: Integer;
  end;

  TNumbering = class(TRALService, INumbering)
  private
    FLast: Integer;
    FLock: TCriticalSection;
  public
    constructor Create(AContainer: TRALServiceContainer; ARequest: TRALRequest); override;
    destructor Destroy; override;
    function Next: Integer;
  end;

  TOrderDesk = class(TRALService, IOrderDesk)
  private
    FNumbering: INumbering;
  public
    constructor Create(AContainer: TRALServiceContainer; ARequest: TRALRequest); override;
    destructor Destroy; override;
    function Place: Integer;
  end;

  TDemo = class
  public
    Services: TRALServiceContainer;
    procedure OrderRoute(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

constructor TNumbering.Create(AContainer: TRALServiceContainer; ARequest: TRALRequest);
begin
  inherited Create(AContainer, ARequest);
  FLock := TCriticalSection.Create;
  FLast := 1000;
  WriteLn('  numbering made (once)');
end;

destructor TNumbering.Destroy;
begin
  FLock.Free;
  inherited Destroy;
end;

function TNumbering.Next: Integer;
begin
  FLock.Acquire;
  try
    Inc(FLast);
    Result := FLast;
  finally
    FLock.Release;
  end;
end;

constructor TOrderDesk.Create(AContainer: TRALServiceContainer; ARequest: TRALRequest);
begin
  inherited Create(AContainer, ARequest);
  // a service asks the container for the services it depends on
  AContainer.Resolve(INumbering, FNumbering, ARequest);
  WriteLn('  order desk made for this request');
end;

destructor TOrderDesk.Destroy;
begin
  WriteLn('  order desk freed with the request');
  inherited Destroy;
end;

function TOrderDesk.Place: Integer;
begin
  Result := FNumbering.Next;
end;

procedure TDemo.OrderRoute(ARequest: TRALRequest; AResponse: TRALResponse);
var
  vDesk: IOrderDesk;
begin
  // 3. the handler asks for the service; it never creates or frees it
  Services.Resolve(IOrderDesk, vDesk, ARequest);
  AResponse.Answer(HTTP_OK, StringRAL(Format('order %d placed', [vDesk.Place])), rctTEXTPLAIN);
end;

var
  FDemo: TDemo;
  FServer: TRALInProcServer;
  FClient: TRALClient;
  FResp: TRALResponse;
  FCall: Integer;
begin
  FDemo := TDemo.Create;
  FDemo.Services := TRALServiceContainer.Create(nil);
  FServer := TRALInProcServer.Create(nil);
  FClient := TRALClient.Create(nil);
  try
    // 1. a class is known to the container by name
    RALRegisterService(TNumbering);
    RALRegisterService(TOrderDesk);

    // 2. each service: a name, its class, how long it lives and the interface it is asked by
    FDemo.Services.AddService('numbering', 'TNumbering', slSingleton,
      '{4B0C1E6A-2D3F-4A5B-8C7D-9E0F1A2B3C4D}');
    FDemo.Services.AddService('orders', 'TOrderDesk', slPerRequest,
      '{4B0C1E6A-2D3F-4A5B-8C7D-9E0F1A2B3C4E}');

    FServer.ServerName := 'shop';
    FServer.CreateRoute('order', FDemo.OrderRoute);
    FServer.Active := True;
    FClient.EngineType := 'InProc';
    FClient.BaseURL.Text := 'inproc://shop';

    for FCall := 1 to 2 do
    begin
      WriteLn('GET /order');
      FClient.Get('order', FResp);
      try
        WriteLn('  answer: ', string(FResp.ResponseText));
      finally
        FResp.Free;
      end;
    end;
    FServer.Active := False;
  finally
    FClient.Free;
    FServer.Free;
    FDemo.Services.Free;
    FDemo.Free;
  end;
end.
