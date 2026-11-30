program RALChatBotExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer,{$ELSE}RALnetHTTPClient, RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALChatMessage, RALChatChannel, RALChatBot, RALChatWebhook,
  RALChatWhatsApp, RALChatMeta;

// A bot that receives by webhook, with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatMetaPackage): the platform calls this program's server (port
// RAL_CHAT_PORT, default 8080) and TRALChatWebhookModule hands each message to the bot.
// The channel is whichever has its variables set (nothing is written to the screen):
//  - WhatsApp: RAL_WHATSAPP_TOKEN, RAL_WHATSAPP_APP_SECRET, RAL_WHATSAPP_VERIFY_TOKEN,
//    RAL_WHATSAPP_PHONE_ID;
//  - Messenger: RAL_MESSENGER_TOKEN, RAL_MESSENGER_APP_SECRET, RAL_MESSENGER_VERIFY_TOKEN,
//    RAL_MESSENGER_PAGE_ID.
// The bot answers /time with the time of the computer and echoes any other text, with how
// many messages that chat has sent (a value kept in the bot's session of the chat).
// Without a channel the program says what is missing and ends. The basics of a server are
// in ConsoleApplication; the channels have their own examples (ChatWhatsAppExample,
// ChatMessengerExample, ChatTelegramExample).

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Time(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
      var AHandled: Boolean);
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
  end;

function Env(const AName: string): string;
begin
  Result := GetEnvironmentVariable(AName);
end;

// the handlers run on a worker of the webhook module, not on the main thread

procedure TDemo.Time(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
  var AHandled: Boolean);
begin
  Bot.Reply(AMessage, StringRAL('It is ' + FormatDateTime('hh:nn:ss', Now) + ' here.'));
end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
var
  vCount: Integer;
begin
  WriteLn(string(AMessage.ChannelName), '/', string(AMessage.ChatId), ': ',
    string(AMessage.Text));
  Flush(Output);
  vCount := StrToIntDef(string(Bot.Sessions.GetValue(AMessage.ChannelName,
    AMessage.ChatId, 'count')), 0) + 1;
  Bot.Sessions.SetValue(AMessage.ChannelName, AMessage.ChatId, 'count',
    StringRAL(IntToStr(vCount)));
  Bot.Reply(AMessage, StringRAL(Format('You said "%s" (message %d of this chat).',
    [string(AMessage.Text), vCount])));
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  WhatsApp: TRALChatWhatsApp;
  Messenger: TRALChatMeta;
  Server: TRALServer;
  Module: TRALChatWebhookModule;
  Command: TRALChatCommand;
  Port: Integer;
begin
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  WhatsApp := nil;
  Messenger := nil;
  Server := nil;
  Module := nil;
  try
    Demo.Bot := Bot;
    // 1. the bot: a command and what to do with any other message
    Bot.OnMessage := Demo.Message;
    Command := Bot.Commands.Add;
    Command.Name := 'time';
    Command.Match := cmmCommand;
    Command.Pattern := 'time';
    Command.OnExecute := Demo.Time;
    // 2. the channel: the platform's token, the App Secret that signs each webhook and
    //    the verify token that proves the URL (a webhook without a valid signature is
    //    refused)
    if (Env('RAL_WHATSAPP_TOKEN') <> '') and (Env('RAL_WHATSAPP_APP_SECRET') <> '') and
      (Env('RAL_WHATSAPP_VERIFY_TOKEN') <> '') and (Env('RAL_WHATSAPP_PHONE_ID') <> '') then
    begin
      WhatsApp := TRALChatWhatsApp.Create(nil);
      WhatsApp.TokenSource := tsEnvironment;
      WhatsApp.TokenName := 'RAL_WHATSAPP_TOKEN';
      WhatsApp.AppSecret := StringRAL(Env('RAL_WHATSAPP_APP_SECRET'));
      WhatsApp.VerifyToken := StringRAL(Env('RAL_WHATSAPP_VERIFY_TOKEN'));
      WhatsApp.PhoneNumberId := StringRAL(Env('RAL_WHATSAPP_PHONE_ID'));
      Bot.Channels.Add.Channel := WhatsApp;
    end
    else if (Env('RAL_MESSENGER_TOKEN') <> '') and (Env('RAL_MESSENGER_APP_SECRET') <> '') and
      (Env('RAL_MESSENGER_VERIFY_TOKEN') <> '') and (Env('RAL_MESSENGER_PAGE_ID') <> '') then
    begin
      Messenger := TRALChatMeta.Create(nil);
      Messenger.TokenSource := tsEnvironment;
      Messenger.TokenName := 'RAL_MESSENGER_TOKEN';
      Messenger.AppSecret := StringRAL(Env('RAL_MESSENGER_APP_SECRET'));
      Messenger.VerifyToken := StringRAL(Env('RAL_MESSENGER_VERIFY_TOKEN'));
      Messenger.PageId := StringRAL(Env('RAL_MESSENGER_PAGE_ID'));
      Bot.Channels.Add.Channel := Messenger;
    end
    else
    begin
      WriteLn('Set the RAL_WHATSAPP_* variables (TOKEN, APP_SECRET, VERIFY_TOKEN, PHONE_ID) ' +
        'or the RAL_MESSENGER_* ones (TOKEN, APP_SECRET, VERIFY_TOKEN, PAGE_ID). ' +
        'Nothing was connected.');
      Exit;
    end;
    // 3. the webhook module: the channel's route (/whatsapp or /meta) on the server
    Port := StrToIntDef(Env('RAL_CHAT_PORT'), 8080);
    Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
    Module := TRALChatWebhookModule.Create(nil);
    Module.Workers := 2;
    Module.Bot := Bot;
    Module.Server := Server;
    Server.Port := Port;
    Server.Active := True;
    if WhatsApp <> nil then
      WriteLn('Webhook: http://localhost:', Port, '/', string(WhatsApp.ChannelName))
    else
      WriteLn('Webhook: http://localhost:', Port, '/', string(Messenger.ChannelName));
    WriteLn('Publish it with HTTPS and give the address to the platform. Press Enter to stop.');
    ReadLn;
    Server.Active := False;
    Bot.Stop;
  finally
    Module.Free;
    Server.Free;
    Messenger.Free;
    WhatsApp.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
