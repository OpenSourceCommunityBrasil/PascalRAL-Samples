program RALProblemJsonExample;

{ Errors as problem+json (RFC 9457): ErrorFormat makes every error RAL builds a
  JSON a front end or gateway reads in one way, and ExceptionMap turns your
  exception class into the right status instead of 500. The basics of a server
  are in ConsoleApplication; here the server runs in memory (InProc). }

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALClient,
  RALInProc;

type
  EValidation = class(Exception);

  TApp = class
    procedure Validate(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Missing(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TApp.Validate(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  raise EValidation.Create('the name is required');
end;

procedure TApp.Missing(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.AnswerProblem(HTTP_NotFound, 'customer 7 does not exist');
end;

procedure Show(AClient: TRALClient; const APath: string);
var
  vResp: TRALResponse;
begin
  vResp := nil;
  AClient.Get(APath, vResp);
  try
    WriteLn(APath, ' -> ', vResp.StatusCode, ' ', vResp.ContentType);
    WriteLn('   ', string(vResp.ResponseText));
  finally
    vResp.Free;
  end;
end;

var
  vServer: TRALInProcServer;
  vClient: TRALClient;
  vApp: TApp;
begin
  vServer := TRALInProcServer.Create(nil);
  vClient := TRALClient.Create(nil);
  vApp := TApp.Create;
  try
    vServer.ServerName := 'problem';
    vServer.CreateRoute('validate', vApp.Validate).Allow([amGET]);
    vServer.CreateRoute('customer', vApp.Missing).Allow([amGET]);

    // 1. every error RAL builds (404, 405, 429, 500...) in the RFC 9457 format
    vServer.ErrorFormat := efProblemJSON;

    // 2. your exception class becomes a status, not a 500
    vServer.ExceptionMap.AddMapping('EValidation', 422, '', 'Invalid data');
    vServer.Active := True;

    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://problem';

    // 3. the three ways to get one: an exception, AnswerProblem, a missing route
    Show(vClient, 'validate');
    Show(vClient, 'customer');
    Show(vClient, 'nothing');
  finally
    vServer.Free;
    vClient.Free;
    vApp.Free;
  end;
end.
