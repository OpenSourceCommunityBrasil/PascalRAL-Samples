program RALChatGatewayExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}RALfpHTTPClient, RALfpHTTPServer,{$ELSE}RALnetHTTPClient, RALIndyServer,{$ENDIF}
  RALTypes, RALServer, RALChatMessage, RALChatChannel, RALChatBot, RALChatWebhook,
  RALChatGateway;

// WARNING: unofficial WhatsApp gateways (Evolution API, WPPConnect, Z-API) break
// WhatsApp's terms of use and the number can be BANNED. Use a spare test number,
// never your main one; for real volume use the official API.
//
// A WhatsApp bot through an Evolution API gateway with PascalRAL (package
// RALModuleChatPackage) that echoes the text it receives. The gateway posts each
// message to this program's webhook (port RAL_GATEWAY_PORT, default 8080, route
// /gateway) with a secret in a header, and the bot answers through the gateway's REST API.
// It needs a gateway of yours already running with a paired test number:
// RAL_GATEWAY_URL (e.g. http://localhost:8081), RAL_GATEWAY_INSTANCE,
// RAL_GATEWAY_APIKEY and RAL_GATEWAY_SECRET (never written to the screen). Without
// them the program says what is missing and ends. Another gateway = another Profile.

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
  Gateway: TRALChatGateway;
  Server: TRALServer;
  Module: TRALChatWebhookModule;
begin
  WriteLn('WARNING: unofficial WhatsApp gateways can get the number BANNED. ' +
    'Use a test number, never your main one.');
  if (GetEnvironmentVariable('RAL_GATEWAY_URL') = '') or
    (GetEnvironmentVariable('RAL_GATEWAY_INSTANCE') = '') or
    (GetEnvironmentVariable('RAL_GATEWAY_APIKEY') = '') or
    (GetEnvironmentVariable('RAL_GATEWAY_SECRET') = '') then
  begin
    WriteLn('Set RAL_GATEWAY_URL, RAL_GATEWAY_INSTANCE, RAL_GATEWAY_APIKEY and ' +
      'RAL_GATEWAY_SECRET (see the README). Nothing was connected.');
    Exit;
  end;
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Gateway := TRALChatGateway.Create(nil);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  Module := TRALChatWebhookModule.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot: what to do with each message that arrives
    Bot.OnMessage := Demo.Message;
    // 2. the channel: a profile fills the gateway's addresses and fields
    Gateway.Profile := gpEvolution;
    Gateway.BaseUrl := StringRAL(GetEnvironmentVariable('RAL_GATEWAY_URL'));
    Gateway.Instance := StringRAL(GetEnvironmentVariable('RAL_GATEWAY_INSTANCE'));
    Gateway.TokenSource := tsEnvironment;
    Gateway.TokenName := 'RAL_GATEWAY_APIKEY';
    // 3. who may call the webhook: the secret the gateway sends in a header
    Gateway.Verification.Secret := StringRAL(GetEnvironmentVariable('RAL_GATEWAY_SECRET'));
    Bot.Channels.Add.Channel := Gateway;
    // 4. the webhook route of the channel, in a module of the server
    Module.Workers := 2;
    Module.Bot := Bot;
    Module.Server := Server;
    Server.Port := StrToIntDef(GetEnvironmentVariable('RAL_GATEWAY_PORT'), 8080);
    Server.Active := True;
    WriteLn('Webhook for the gateway: http://<this machine>:', Server.Port, '/',
      string(Gateway.ChannelName), '. Press Enter to stop.');
    ReadLn;
    Server.Active := False;
    Bot.Stop;
  finally
    Module.Free;
    Server.Free;
    Gateway.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
