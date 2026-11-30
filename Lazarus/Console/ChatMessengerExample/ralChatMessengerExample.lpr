program ralChatMessengerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer,{$ELSE}RALnetHTTPClient, RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALChatMessage, RALChatChannel, RALChatBot, RALChatWebhook,
  RALChatMeta;

// A Facebook Messenger bot (the same channel serves Instagram messages) with PascalRAL
// (packages RALModuleChatPackage and RALModuleChatMetaPackage). Meta calls this program's
// webhook (port RAL_CHAT_PORT, default 8080, route /meta) and the bot answers through the
// Graph API. Needs a Meta app of yours: RAL_MESSENGER_TOKEN (page access token),
// RAL_MESSENGER_APP_SECRET, RAL_MESSENGER_VERIFY_TOKEN and RAL_MESSENGER_PAGE_ID; none is
// written to the screen. Without them the program says what is missing and ends.
// The basics of a server are in ConsoleApplication, the webhook module in ChatBotExample.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Start(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
      var AHandled: Boolean);
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
    procedure Callback(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
  end;

function Env(const AName: string): string;
begin
  Result := GetEnvironmentVariable(AName);
end;

// the handlers run on a worker of the webhook module

procedure TDemo.Start(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
  var AHandled: Boolean);
var
  vAnswer: TRALChatMessage;
begin
  vAnswer := TRALChatMessage.Create;
  try
    vAnswer.Text := 'Hello! I am a PascalRAL bot. Do you like Pascal?';
    vAnswer.AddButton('yes', 'Yes');
    vAnswer.AddButton('very', 'Very much');
    Bot.Reply(AMessage, vAnswer); // the bot copies it
  finally
    vAnswer.Free;
  end;
end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  WriteLn('received: ', string(AMessage.Text));
  Flush(Output);
  Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '". Send /start.'));
end;

procedure TDemo.Callback(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  // the id given to AddButton comes back in CallbackData
  if AMessage.CallbackData = 'very' then
    Bot.Reply(AMessage, 'Me too!')
  else
    Bot.Reply(AMessage, 'Good.');
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  Messenger: TRALChatMeta;
  Server: TRALServer;
  Module: TRALChatWebhookModule;
  Command: TRALChatCommand;
  Port: Integer;
begin
  if (Env('RAL_MESSENGER_TOKEN') = '') or (Env('RAL_MESSENGER_APP_SECRET') = '') or
    (Env('RAL_MESSENGER_VERIFY_TOKEN') = '') or (Env('RAL_MESSENGER_PAGE_ID') = '') then
  begin
    WriteLn('Set RAL_MESSENGER_TOKEN, RAL_MESSENGER_APP_SECRET, RAL_MESSENGER_VERIFY_TOKEN ' +
      'and RAL_MESSENGER_PAGE_ID (see the README). Nothing was connected.');
    Exit;
  end;
  Port := StrToIntDef(Env('RAL_CHAT_PORT'), 8080);
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Messenger := TRALChatMeta.Create(nil);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Module := TRALChatWebhookModule.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: messages, button answers and the /start command
    Bot.OnMessage := Demo.Message;
    Bot.OnCallback := Demo.Callback;
    Command := Bot.Commands.Add;
    Command.Name := 'start';
    Command.Match := cmmCommand;
    Command.Pattern := 'start';
    Command.OnExecute := Demo.Start;
    // 2. the channel: the page token, the App Secret that signs each webhook, the token
    //    Meta sends to verify the URL and the id of the page that sends
    Messenger.TokenSource := tsEnvironment;
    Messenger.TokenName := 'RAL_MESSENGER_TOKEN';
    Messenger.AppSecret := StringRAL(Env('RAL_MESSENGER_APP_SECRET'));
    Messenger.VerifyToken := StringRAL(Env('RAL_MESSENGER_VERIFY_TOKEN'));
    Messenger.PageId := StringRAL(Env('RAL_MESSENGER_PAGE_ID'));
    Bot.Channels.Add.Channel := Messenger;
    // 3. the webhook module answers Meta at <server>/meta
    Module.Bot := Bot;
    Module.Server := Server;
    Server.Port := Port;
    Server.Active := True;
    WriteLn('Webhook: http://localhost:', Port, '/', string(Messenger.ChannelName),
      ' (publish it with HTTPS; object page, fields messages, messaging_postbacks)');
    WriteLn('Press Enter to stop.');
    ReadLn;
    Server.Active := False;
    Bot.Stop;
  finally
    Module.Free;
    Server.Free;
    Messenger.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
