program ralChatSlackExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALnetHTTPClient,{$ENDIF}
  RALTypes, RALChatMessage, RALChatChannel, RALChatBot, RALChatSlack;

// A Slack bot with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatSlackPackage) that echoes what people write to it, by Socket Mode:
// the bot opens the connection to Slack, so no public server is needed.
// It needs a Slack app of yours (see the README): RAL_SLACK_TOKEN is the bot token
// (xoxb-...) and RAL_SLACK_APP_TOKEN the app token (xapp-..., scope
// connections:write). Neither is written to the screen. Without them the program
// says what is missing and ends.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
    procedure Error(Sender: TObject; AChannel: TRALChatChannel; const AText: string);
  end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  // runs on the channel's thread
  WriteLn('received: ', string(AMessage.Text));
  Flush(Output);
  Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '".'));
end;

procedure TDemo.Error(Sender: TObject; AChannel: TRALChatChannel; const AText: string);
begin
  WriteLn('error: ', AText);
  Flush(Output);
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  Slack: TRALChatSlack;
begin
  if (GetEnvironmentVariable('RAL_SLACK_TOKEN') = '') or
    (GetEnvironmentVariable('RAL_SLACK_APP_TOKEN') = '') then
  begin
    WriteLn('Set RAL_SLACK_TOKEN (the xoxb bot token) and RAL_SLACK_APP_TOKEN (the ' +
      'xapp app token): create the app at api.slack.com/apps (see the README). ' +
      'Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Slack := TRALChatSlack.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: what to do with each message that arrives
    Bot.OnMessage := Demo.Message;
    Bot.OnError := Demo.Error;
    // 2. the channel: the bot token is read from the environment on each use
    Slack.TokenSource := tsEnvironment;
    Slack.TokenName := 'RAL_SLACK_TOKEN';
    // 3. Socket Mode: the app token opens a WebSocket to Slack, no server needed
    Slack.AppTokenName := 'RAL_SLACK_APP_TOKEN';
    Slack.ReceiveMode := crmPolling;
    // 4. link channel and bot, then start
    Slack.Bot := Bot;
    Bot.Channels.Add.Channel := Slack;
    Slack.Active := True;
    WriteLn('Slack bot running: write to the bot or mention it in a channel. Press Enter to stop.');
    ReadLn;
    Slack.Active := False;
    Bot.Stop;
  finally
    Slack.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
