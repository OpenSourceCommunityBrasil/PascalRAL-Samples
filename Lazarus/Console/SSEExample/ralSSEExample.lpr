program ralSSEExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALConsts, RALRequest, RALResponse, RALClient, RALSSE,
  {$IFDEF FPC}
  RALfpHTTPServer, RALfpHTTPClient;
  {$ELSE}
  RALIndyServer, RALIndyClient;
  {$ENDIF}

// Server-Sent Events: the server sends events while the route runs (SendEvent) and the
// client gets each one when it arrives (OnServerEvent), with its id, event name and data.
// Both ends are here because the scheme only shows with both; the basics of a server
// are in ConsoleApplication. The engine must send live (Indy, fpHTTP, Sagui,
// Synopse smThreads), see the wiki page resposta-em-fluxo.

type
  {$IFDEF FPC}
  TServer = TRALfpHttpServer;
  {$ELSE}
  TServer = TRALIndyServer;
  {$ENDIF}

  TDemo = class
  public
    procedure Progress(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure Arrived(ASender: TObject; AResponse: TRALResponse;
      const AEvent: TRALSSEEvent; var ACancel: boolean);
  end;

procedure TDemo.Progress(ARequest: TRALRequest; AResponse: TRALResponse);
var
  I: Integer;
begin
  // 1. each SendEvent is one event: data, event name and id (the first one also commits
  // the response as text/event-stream); False means the client went away
  for I := 1 to 4 do
  begin
    if not AResponse.SendEvent(StringRAL('{"step":' + IntToStr(I) + '}'), 'progress',
      StringRAL(IntToStr(I))) then
      Exit;
    Sleep(200);
  end;
  AResponse.SendEvent('finished', 'done', '5');
end;

procedure TDemo.Arrived(ASender: TObject; AResponse: TRALResponse;
  const AEvent: TRALSSEEvent; var ACancel: boolean);
begin
  // 2. one complete event; ACancel := True would close the connection
  WriteLn('id=', string(AEvent.Id), ' event=', string(AEvent.Event),
    ' data=', string(AEvent.Data));
end;

var
  Demo: TDemo;
  Server: TServer;
  Client: TRALClient;
  Response: TRALResponse;
begin
  Demo := TDemo.Create;
  Server := TServer.Create(nil);
  Client := TRALClient.Create(nil);
  try
    Server.Port := 0; // any free port, BoundPort says which
    // the route is marked Streaming: Sagui runs it on a thread of its own
    Server.CreateRoute('progress', Demo.Progress).Streaming := True;
    Server.Active := True;
    Client.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    Client.BaseURL.Text := 'http://127.0.0.1:' + IntToStr(Server.BoundPort);

    // 3. the call returns when the stream ends; the events came in Arrived meanwhile
    Response := nil;
    Client.Get('progress', Demo.Arrived, Response);
    try
      WriteLn('status ', Response.StatusCode, ', ', Response.ContentType);
    finally
      Response.Free;
    end;
  finally
    Client.Free;
    Server.Free;
    Demo.Free;
  end;
end.
