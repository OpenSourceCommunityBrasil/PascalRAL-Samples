program RALChatTelegramExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALnetHTTPClient,{$ENDIF}
  RALTypes, RALChatMessage, RALChatChannel, RALChatBot, RALChatTelegram;

// A Telegram bot with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatTelegramPackage) that receives by polling: the bot asks Telegram for
// news, so no public server is needed. RAL_TELEGRAM_TOKEN holds the token that
// @BotFather gives (/newbot); it is never written to the screen. Without it the
// program says what is missing and ends. The bot and its commands are explained in
// ChatBotExample.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Start(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage;
      var AHandled: Boolean);
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
    procedure Callback(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
    procedure Error(Sender: TObject; AChannel: TRALChatChannel; const AText: string);
  end;

// the handlers run on the polling thread of the channel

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
  case AMessage.Kind of
    ckText:
      Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '".'));
    ckImage:
      Bot.Reply(AMessage, StringRAL(Format('A picture of %d bytes, thank you.',
        [AMessage.Media.Size])));
  else
    Bot.Reply(AMessage, 'I only understand text and pictures.');
  end;
end;

procedure TDemo.Callback(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  // the id given to AddButton comes back in CallbackData
  if AMessage.CallbackData = 'very' then
    Bot.Reply(AMessage, 'Me too!')
  else
    Bot.Reply(AMessage, 'Good.');
end;

procedure TDemo.Error(Sender: TObject; AChannel: TRALChatChannel; const AText: string);
begin
  WriteLn('error: ', AText);
  Flush(Output);
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  Telegram: TRALChatTelegram;
  Command: TRALChatCommand;
  Report: StringRAL;
begin
  if GetEnvironmentVariable('RAL_TELEGRAM_TOKEN') = '' then
  begin
    WriteLn('Set RAL_TELEGRAM_TOKEN (the token @BotFather gives with /newbot). ' +
      'Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Telegram := TRALChatTelegram.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: messages, button answers and errors
    Bot.OnMessage := Demo.Message;
    Bot.OnCallback := Demo.Callback;
    Bot.OnError := Demo.Error;
    Command := Bot.Commands.Add;
    Command.Name := 'start';
    Command.Match := cmmCommand;
    Command.Pattern := 'start';
    Command.OnExecute := Demo.Start;
    // 2. the channel: the token is read from the environment on each use
    Telegram.TokenSource := tsEnvironment;
    Telegram.TokenName := 'RAL_TELEGRAM_TOKEN';
    // 3. polling: the bot asks Telegram for news
    Telegram.ReceiveMode := crmPolling;
    // 4. link channel and bot, check the token, start
    Telegram.Bot := Bot;
    Bot.Channels.Add.Channel := Telegram;
    if not Telegram.TestToken(Report) then
    begin
      WriteLn('Telegram refused the token: ', string(Report));
      Exit;
    end;
    WriteLn(string(Report));
    Telegram.Active := True;
    WriteLn('Talk to the bot (/start, text, a picture). Press Enter to stop.');
    ReadLn;
    Telegram.Active := False;
    Bot.Stop;
  finally
    Telegram.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
