program ralHubExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPServer,{$ELSE}RALIndyServer,{$ENDIF}
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse, RALJson,
  RALWebSocketServer, RALWebSocketHub, RALWebSocketHubClient;

// A hub is a WebSocket with a protocol on top: clients call named methods and
// receive named events, and the server sends an event to everybody, to a group
// or to one user. The basics of a server are in ConsoleApplication. Run it with
// --serve to chat from two browser tabs at http://localhost:8090/.
// The hub reaches several servers through a backplane: HubRedisExample, HubMQTTExample.

const
  PAGE_HTML =
    '<!DOCTYPE html><html><head><meta charset="utf-8"><title>RAL hub</title></head><body>' +
    '<h3>RAL hub chat (room: lobby)</h3><div id="log"></div>' +
    '<input id="t" size="40" placeholder="type and press Enter">' +
    // ralhub.js is served by the hub module itself
    '<script src="/ralhub.js"></script><script>' +
    'var hub = new RalHub(''/chat'');' +
    'hub.on(''Chat.Message'', function(t){' +
    ' var d = document.createElement(''div''); d.textContent = t;' +
    ' document.getElementById(''log'').appendChild(d); });' +
    'hub.start().then(function(){ return hub.join(''lobby''); });' +
    'document.getElementById(''t'').addEventListener(''keydown'', function(e){' +
    ' if (e.key === ''Enter'' && this.value) {' +
    '  hub.invoke(''Chat.Send'', ''lobby'', this.value); this.value = ''''; } });' +
    '</script></body></html>';

type
  TApp = class
  public
    Name: string;
    procedure ChatSend(ACall: TRALHubCall);
    procedure Page(ARequest: TRALRequest; AResponse: TRALResponse);
    procedure HubEvent(ASender: TRALHubClient; const ATarget: StringRAL; AArgs: TRALJSONArray);
  end;

procedure TApp.ChatSend(ACall: TRALHubCall);
begin
  // 3. a method of the hub; args: [room, text]. The event goes only to the
  //    connections that joined the room
  ACall.Hub.EmitToGroup(ACall.ArgAsString(0), 'Chat.Message',
    '[' + RALHubQuote(ACall.ArgAsString(1)) + ']');
  ACall.ReturnJSON('true');
end;

procedure TApp.Page(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, PAGE_HTML, rctTEXTHTML);
end;

procedure TApp.HubEvent(ASender: TRALHubClient; const ATarget: StringRAL; AArgs: TRALJSONArray);
begin
  // runs on the client's reading thread
  WriteLn(Name, ' got ', string(ATarget), ' ', string(AArgs.ToJSON));
  Flush(Output);
end;

var
  vApp, vOther: TApp;
  vServer: TRALServer;
  vHub: TRALHubModule;
  vIn, vOut: TRALHubClient;
begin
  vApp := TApp.Create;
  vOther := TApp.Create;
  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  vHub := TRALHubModule.Create(nil);
  vIn := TRALHubClient.Create(nil);
  vOut := TRALHubClient.Create(nil);
  try
    // 1. the hub: a WebSocket route at Path; ClientGroups lets a client join groups
    vHub.Server := vServer;
    vHub.Path := '/chat';
    vHub.ClientGroups := True;

    // 2. the methods clients can call (the hub also serves /ralhub.js, the browser client)
    vHub.Methods.AddMethod('Chat.Send', vApp.ChatSend);
    vServer.CreateRoute('/', vApp.Page);
    vServer.Port := 8090;
    vServer.Active := True;
    WriteLn('Hub at ws://localhost:8090/chat, page at http://localhost:8090/');
    Flush(Output);

    // 4. two Delphi/Lazarus clients: one in the lobby, one in another room
    vApp.Name := 'lobby client';
    vOther.Name := 'other client';
    vIn.URL := 'ws://127.0.0.1:8090/chat';
    vIn.OnHubEvent := vApp.HubEvent;
    vOut.URL := 'ws://127.0.0.1:8090/chat';
    vOut.OnHubEvent := vOther.HubEvent;
    vIn.Connect;
    vOut.Connect;
    vIn.JoinGroup('lobby');
    vOut.JoinGroup('other');
    WriteLn('Chat.Send returned ', string(vIn.Invoke('Chat.Send', '["lobby","hello"]')));
    Flush(Output);
    Sleep(500);
    vIn.Disconnect;
    vOut.Disconnect;

    if ParamStr(1) = '--serve' then
    begin
      WriteLn('Press ENTER to finish');
      ReadLn;
    end;
    vServer.Active := False;
  finally
    vOut.Free;
    vIn.Free;
    vHub.Free;
    vServer.Free;
    vOther.Free;
    vApp.Free;
  end;
end.
