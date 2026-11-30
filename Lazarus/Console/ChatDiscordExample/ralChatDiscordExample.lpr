program ralChatDiscordExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient,{$ELSE}RALnetHTTPClient,{$ENDIF}
  RALTypes, RALChatMessage, RALChatChannel, RALChatBot, RALChatDiscord;

// A Discord bot with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatDiscordPackage) that echoes what people write in a channel.
// It needs a bot of yours: the token comes from RAL_DISCORD_TOKEN (never written
// to the screen). Without it the program says what is missing and ends. The
// "Message Content Intent" must be on in the Discord developer portal.
// Receiving by gateway (a WebSocket the bot opens) needs no public server; slash
// commands and buttons need an HTTPS webhook (see the wiki).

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
  Discord: TRALChatDiscord;
begin
  if GetEnvironmentVariable('RAL_DISCORD_TOKEN') = '' then
  begin
    WriteLn('RAL_DISCORD_TOKEN is not set: create a bot in the Discord developer portal ' +
      'and put its token there (see the README). Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Discord := TRALChatDiscord.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: what to do with each message that arrives
    Bot.OnMessage := Demo.Message;
    Bot.OnError := Demo.Error;
    // 2. the channel: the token is read from the environment on each use
    Discord.TokenSource := tsEnvironment;
    Discord.TokenName := 'RAL_DISCORD_TOKEN';
    Discord.ApplicationId := StringRAL(GetEnvironmentVariable('RAL_DISCORD_APP_ID'));
    // 3. polling = the Discord gateway: the bot opens the connection, no server needed
    Discord.ReceiveMode := crmPolling;
    // 4. link channel and bot, then start
    Discord.Bot := Bot;
    Bot.Channels.Add.Channel := Discord;
    Discord.Active := True;
    WriteLn('Discord bot running: write in a channel the bot can see. Press Enter to stop.');
    ReadLn;
    Discord.Active := False;
    Bot.Stop;
  finally
    Discord.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
