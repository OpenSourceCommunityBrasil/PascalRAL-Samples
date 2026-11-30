program ralChatTeamsExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer,{$ELSE}RALnetHTTPClient, RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALChatMessage, RALChatChannel, RALChatBot, RALChatWebhook,
  RALChatTeams;

// A Microsoft Teams bot with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatTeamsPackage) that echoes what people write to it. Teams calls the
// bot, so the program starts a server (port RAL_TEAMS_PORT, default 3978) whose
// route /teams must be reached by Microsoft over HTTPS: put a tunnel or a reverse
// proxy in front of it and give that address as the Azure Bot's messaging endpoint.
// It needs an Azure Bot of yours (see the README): RAL_TEAMS_APP_ID, RAL_TEAMS_TENANT_ID
// and RAL_TEAMS_SECRET (never written to the screen). Without them the program says
// what is missing and ends.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
  end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  // runs on a worker of the webhook module
  WriteLn('received: ', string(AMessage.Text));
  Flush(Output);
  Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '".'));
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  Teams: TRALChatTeams;
  Server: TRALServer;
  Module: TRALChatWebhookModule;
begin
  if (GetEnvironmentVariable('RAL_TEAMS_APP_ID') = '') or
    (GetEnvironmentVariable('RAL_TEAMS_TENANT_ID') = '') or
    (GetEnvironmentVariable('RAL_TEAMS_SECRET') = '') then
  begin
    WriteLn('Set RAL_TEAMS_APP_ID, RAL_TEAMS_TENANT_ID and RAL_TEAMS_SECRET: create a ' +
      'single-tenant Azure Bot (see the README). Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Teams := TRALChatTeams.Create(nil);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Module := TRALChatWebhookModule.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: what to do with each message that arrives
    Bot.OnMessage := Demo.Message;
    // 2. the channel: the Azure Bot's identity; the secret is read from the environment
    Teams.AppId := StringRAL(GetEnvironmentVariable('RAL_TEAMS_APP_ID'));
    Teams.TenantId := StringRAL(GetEnvironmentVariable('RAL_TEAMS_TENANT_ID'));
    Teams.TokenSource := tsEnvironment;
    Teams.TokenName := 'RAL_TEAMS_SECRET';
    Teams.Bot := Bot;
    Bot.Channels.Add.Channel := Teams;
    // 3. the webhook: a module of the server gives each channel its route (/teams);
    // the channel checks the JWT of every activity before the bot sees it
    Module.Workers := 2;
    Module.Bot := Bot;
    Module.Server := Server;
    Server.Port := StrToIntDef(GetEnvironmentVariable('RAL_TEAMS_PORT'), 3978);
    Server.Active := True;
    WriteLn('Messaging endpoint to give Azure: <public https address>/',
      string(Teams.ChannelName), ' (local port ', Server.Port, '). Press Enter to stop.');
    ReadLn;
    Server.Active := False;
    Bot.Stop;
  finally
    Module.Free;
    Server.Free;
    Teams.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
