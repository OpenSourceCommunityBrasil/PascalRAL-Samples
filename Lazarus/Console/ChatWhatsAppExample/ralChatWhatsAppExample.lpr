program ralChatWhatsAppExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer,{$ELSE}RALnetHTTPClient, RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALChatMessage, RALChatChannel, RALChatBot, RALChatWebhook,
  RALChatWhatsApp;

// A WhatsApp bot on the official Cloud API with PascalRAL (packages RALModuleChatPackage
// and RALModuleChatMetaPackage). Meta calls this program's webhook (port RAL_CHAT_PORT,
// default 8080, route /whatsapp) and the bot answers through the Cloud API. Needs a Meta
// app of yours: RAL_WHATSAPP_TOKEN, RAL_WHATSAPP_APP_SECRET, RAL_WHATSAPP_VERIFY_TOKEN and
// RAL_WHATSAPP_PHONE_ID (none is written to the screen); RAL_WHATSAPP_TEMPLATE (default
// hello_world) and RAL_WHATSAPP_TEMPLATE_LANG (default en_US) name the approved template
// that /template sends. Without the four first the program says what is missing and ends.
// The basics of a server are in ConsoleApplication, the webhook module in ChatBotExample.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Template(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
      var AHandled: Boolean);
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
  end;

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

// runs on a worker of the webhook module
procedure TDemo.Template(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
  var AHandled: Boolean);
var
  vTemplate: TRALChatMessage;
begin
  // a template with variables takes them in the array, in order: ['Ana', '#123']
  vTemplate := TRALChatWhatsApp.TemplateMessage(AMessage.ChatId,
    StringRAL(Env('RAL_WHATSAPP_TEMPLATE', 'hello_world')),
    StringRAL(Env('RAL_WHATSAPP_TEMPLATE_LANG', 'en_US')), []);
  try
    Bot.Send(string(AMessage.ChannelName), vTemplate); // the bot copies it
  finally
    vTemplate.Free;
  end;
end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  WriteLn('received: ', string(AMessage.Text));
  Flush(Output);
  Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '". Send /template.'));
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  WhatsApp: TRALChatWhatsApp;
  Server: TRALServer;
  Module: TRALChatWebhookModule;
  Command: TRALChatCommand;
  Port: Integer;
begin
  if (Env('RAL_WHATSAPP_TOKEN', '') = '') or (Env('RAL_WHATSAPP_APP_SECRET', '') = '') or
    (Env('RAL_WHATSAPP_VERIFY_TOKEN', '') = '') or (Env('RAL_WHATSAPP_PHONE_ID', '') = '') then
  begin
    WriteLn('Set RAL_WHATSAPP_TOKEN, RAL_WHATSAPP_APP_SECRET, RAL_WHATSAPP_VERIFY_TOKEN ' +
      'and RAL_WHATSAPP_PHONE_ID (see the README). Nothing was connected.');
    Exit;
  end;
  Port := StrToIntDef(Env('RAL_CHAT_PORT', ''), 8080);
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  WhatsApp := TRALChatWhatsApp.Create(nil);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Module := TRALChatWebhookModule.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: the messages and the /template command
    Bot.OnMessage := Demo.Message;
    Command := Bot.Commands.Add;
    Command.Name := 'template';
    Command.Match := cmmCommand;
    Command.Pattern := 'template';
    Command.OnExecute := Demo.Template;
    // 2. the channel: the Cloud API token, the App Secret that signs each webhook, the
    //    token Meta sends to verify the URL and the id of the number that sends
    WhatsApp.TokenSource := tsEnvironment;
    WhatsApp.TokenName := 'RAL_WHATSAPP_TOKEN';
    WhatsApp.AppSecret := StringRAL(Env('RAL_WHATSAPP_APP_SECRET', ''));
    WhatsApp.VerifyToken := StringRAL(Env('RAL_WHATSAPP_VERIFY_TOKEN', ''));
    WhatsApp.PhoneNumberId := StringRAL(Env('RAL_WHATSAPP_PHONE_ID', ''));
    Bot.Channels.Add.Channel := WhatsApp;
    // 3. the webhook module answers Meta at <server>/whatsapp
    Module.Bot := Bot;
    Module.Server := Server;
    Server.Port := Port;
    Server.Active := True;
    WriteLn('Webhook: http://localhost:', Port, '/', string(WhatsApp.ChannelName),
      ' (publish it with HTTPS; object whatsapp_business_account, field messages)');
    WriteLn('Press Enter to stop.');
    ReadLn;
    Server.Active := False;
    Bot.Stop;
  finally
    Module.Free;
    Server.Free;
    WhatsApp.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
