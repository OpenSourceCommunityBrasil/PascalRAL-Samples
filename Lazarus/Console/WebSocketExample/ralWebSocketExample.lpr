program ralWebSocketExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALWebSocket, RALWebSocketServer, RALWebSocketClient;

// A WebSocket route keeps the connection open after the handshake, and server and
// client send messages to each other whenever they want (chat, live panels,
// notifications). The basics of a server are in ConsoleApplication. Run it with
// --serve to keep the server up for a browser or another client (ws://localhost:8090/ws/echo).
// For calls, events and groups on top of WebSocket, see HubExample.

type
  TApp = class
  public
    procedure Echo(AConnection: TRALWebSocketConnection; AMessage: TRALWebSocketMessage);
    procedure ClientMessage(ASender: TRALWebSocketClient; AMessage: TRALWebSocketMessage);
  end;

procedure TApp.Echo(AConnection: TRALWebSocketConnection; AMessage: TRALWebSocketMessage);
begin
  // 2. runs on a server thread for each message; Send only queues it (the
  //    connection's outbox is bounded by MaxQueued, 4 MB, and a thread drains it)
  AConnection.Send('echo: ' + AMessage.Text);
end;

procedure TApp.ClientMessage(ASender: TRALWebSocketClient; AMessage: TRALWebSocketMessage);
begin
  // runs on the client's reading thread
  WriteLn('client received: ', string(AMessage.Text));
  Flush(Output);
end;

var
  vApp: TApp;
  vServer: TRALServer;
  vSockets: TRALWebSocketModule;
  vRoute: TRALWebSocketRoute;
  vClient: TRALWebSocketClient;
begin
  vApp := TApp.Create;
  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  vSockets := TRALWebSocketModule.Create(nil);
  vClient := TRALWebSocketClient.Create(nil);
  try
    // 1. the module and one route: ws://host:port/ws/echo
    vSockets.Server := vServer;
    vSockets.Domain := '/ws';
    vRoute := vSockets.CreateWebSocketRoute('/echo', vApp.Echo);
    // permessage-deflate: compresses the messages when the client offers it
    vRoute.Deflate := True;
    vServer.Port := 8090;
    vServer.Active := True;
    WriteLn('WebSocket echo at ws://localhost:8090/ws/echo');
    Flush(Output);

    // 3. the client: connect, send, and read what comes back in OnMessage
    vClient.URL := 'ws://127.0.0.1:8090/ws/echo';
    vClient.OnMessage := vApp.ClientMessage;
    vClient.Connect;
    vClient.Send('ping');
    Sleep(500);
    vClient.Disconnect;

    if ParamStr(1) = '--serve' then
    begin
      WriteLn('Press ENTER to finish');
      ReadLn;
    end;
    vServer.Active := False;
  finally
    vClient.Free;
    vSockets.Free;
    vServer.Free;
    vApp.Free;
  end;
end.
