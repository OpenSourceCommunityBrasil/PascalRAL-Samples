program ralChatWhatsAppWebExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALChatMessage, RALChatChannel, RALChatBot, RALChatWhatsAppWeb;

// WARNING: this does NOT use WhatsApp's official API. The program becomes a linked
// device of an ordinary number, as WhatsApp Web does, and that breaks WhatsApp's
// terms: the number can be BANNED, and the protocol can change without notice.
// Use a spare TEST number, never your main one, and send little.
//
// A WhatsApp Web bot with PascalRAL (packages RALModuleChatPackage and
// RALModuleChatWhatsAppWebPackage) that pairs and echoes the text it receives.
// To avoid connecting by accident nothing starts until RAL_WAWEB_TEST=yes says the
// number is a test number. RAL_WAWEB_PHONE (digits with the country code, e.g.
// 5531999998888) asks for a pairing CODE to type on the phone; without it the QR
// text is printed instead. The session stays in wawebsession.store: the next run
// does not pair again.

type
  TDemo = class
  public
    Bot: TRALChatBot;
    procedure Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
    procedure QRCode(Sender: TRALChatWhatsAppWeb; const AText: StringRAL);
    procedure LoggedIn(Sender: TObject);
  end;

procedure TDemo.Message(Sender: TObject; AChannel: TRALChatChannel; AMessage: TRALChatMessage);
begin
  // runs on the channel's thread
  WriteLn('received: ', string(AMessage.Text));
  Flush(Output);
  Bot.Reply(AMessage, StringRAL('You said "' + string(AMessage.Text) + '".'));
end;

procedure TDemo.QRCode(Sender: TRALChatWhatsAppWeb; const AText: StringRAL);
begin
  // draw this text as a QR code and scan it in Linked devices > Link a device
  WriteLn('QR text (draw it as a QR code): ', string(AText));
  Flush(Output);
end;

procedure TDemo.LoggedIn(Sender: TObject);
begin
  WriteLn('Linked as ', string(TRALChatWhatsAppWeb(Sender).Jid), '. Write to it from another phone.');
  Flush(Output);
end;

var
  Demo: TDemo;
  Bot: TRALChatBot;
  Whats: TRALChatWhatsAppWeb;
  Phone: string;
  Wait: Integer;
begin
  WriteLn('WARNING: WhatsApp Web without the official API can get the number BANNED. ' +
    'Use a test number, never your main one.');
  if GetEnvironmentVariable('RAL_WAWEB_TEST') <> 'yes' then
  begin
    WriteLn('Set RAL_WAWEB_TEST=yes (the number is a test number) and, to pair by code, ' +
      'RAL_WAWEB_PHONE (see the README). Nothing was connected.');
    Exit;
  end;
  Phone := GetEnvironmentVariable('RAL_WAWEB_PHONE');
  Demo := TDemo.Create;
  Bot := TRALChatBot.Create(nil);
  Whats := TRALChatWhatsAppWeb.Create(nil);
  try
    Demo.Bot := Bot;
    // 1. the bot, and the file where the session is kept between runs
    Bot.OnMessage := Demo.Message;
    Bot.PersistFile := 'wawebsession.store';
    // 2. the channel: the QR text arrives in OnQRCode on the first pairing
    Whats.OnQRCode := Demo.QRCode;
    Whats.OnLoggedIn := Demo.LoggedIn;
    Whats.Bot := Bot;
    Bot.Channels.Add.Channel := Whats;
    // 3. start: a thread connects, pairs and reconnects
    Whats.Active := True;
    // 4. or pair by code: asked while the channel waits for the pairing, typed on the
    // phone in Linked devices > Link with phone number
    if Phone <> '' then
    begin
      Wait := 0;
      while (Whats.State <> cwsPairing) and (Whats.State <> cwsOnline) and (Wait < 300) do
      begin
        Sleep(100);
        Inc(Wait);
      end;
      if Whats.State = cwsPairing then
        WriteLn('Pairing code to type on the phone: ',
          string(Whats.RequestPairingCode(StringRAL(Phone))));
    end;
    WriteLn('Running. Press Enter to stop.');
    ReadLn;
    Whats.Active := False;
    Bot.Stop;
  finally
    Whats.Free;
    Bot.Free;
    Demo.Free;
  end;
end.
