program ralResponseCacheExample;

{ Response cache: TRALResponseCachePlugin keeps the 200 answers of GET routes
  for some seconds (X-Cache: HIT, Age) and gives every GET answer an ETag, so a
  client that asks again with If-None-Match gets 304 and no body. The basics of
  a server are in ConsoleApplication; here the server runs in memory (InProc). }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc, RALResponseCache, RALParams;

type
  TApp = class
    FCalls: Integer;
    procedure Products(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Products(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // the counter shows when the handler really ran
  Inc(FCalls);
  AResponse.Answer(HTTP_OK, '{"products":["coffee","bread"],"handler_calls":' +
    StringRAL(IntToStr(FCalls)) + '}', rctAPPLICATIONJSON);
end;

function HeaderOf(AResp: TRALResponse; const AName: string): string;
var
  vParam: TRALParam;
begin
  vParam := AResp.Params.GetKind[StringRAL(AName), rpkHEADER];
  if vParam = nil then
    Result := '-'
  else
    Result := string(vParam.AsString);
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vCache: TRALResponseCachePlugin;
  vApp: TApp;
  vResp: TRALResponse;
  vETag: string;
  i: Integer;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vCache := TRALResponseCachePlugin.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'cache';
    vServer.CreateRoute('products', vApp.Products).Allow([amGET]);

    // 1. /products stays 30 seconds in the cache
    vCache.CacheRoutes.AddRoute('/products', 30);
    vCache.Server := vServer;
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://cache';

    // 2. the second call is answered by the cache: the handler does not run
    vETag := '';
    for i := 1 to 2 do
    begin
      vResp := nil;
      vClient.Get('products', vResp);
      try
        WriteLn('call ', i, ': ', vResp.StatusCode, '  X-Cache: ',
          HeaderOf(vResp, 'X-Cache'), '  ', string(vResp.ResponseText));
        vETag := HeaderOf(vResp, 'ETag');
      finally
        vResp.Free;
      end;
    end;

    // 3. asking again with the ETag: 304, the body does not travel
    vResp := nil;
    vClient.Request.AddHeader('If-None-Match', StringRAL(vETag));
    vClient.Get('products', vResp);
    try
      WriteLn('with If-None-Match: ', vResp.StatusCode);
    finally
      vResp.Free;
    end;
  finally
    vCache.Free;
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
