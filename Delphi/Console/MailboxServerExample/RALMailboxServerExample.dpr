program RALMailboxServerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALSMTPServer, RALMailStore, RALIMAPServer;

// A small mail server with PascalRAL (package RALModuleMailPackage): a
// TRALSMTPServer receives mail for @example.com and drops it into the mailbox of
// the user before the @, kept by a TRALMailStore in a folder; a TRALIMAPServer
// serves those mailboxes. Ports: RAL_SMTP_PORT (default 2525) and RAL_IMAP_PORT
// (default 1143). Read the mailbox with IMAPClientExample or any mail program.
// No TLS, so no OpenSSL is needed; in real use fill SSL.CertFile/KeyFile and set
// SSL.Enabled on both servers (ports 465/993 open too).

var
  GStore: TRALMailStore;

function EnvPort(const AName: string; ADefault: Integer): Integer;
begin
  Result := StrToIntDef(GetEnvironmentVariable(AName), ADefault);
end;

type
  TDemo = class
  public
    procedure Rcpt(Sender: TObject; ASession: TRALSMTPSession; const AAddress: StringRAL;
      var ACode: IntegerRAL; var AReply: StringRAL);
    procedure Message(Sender: TObject; ASession: TRALSMTPSession; AEnvelope: TRALSMTPEnvelope;
      AData: TStream; var ACode: IntegerRAL; var AReply: StringRAL);
  end;

procedure TDemo.Rcpt(Sender: TObject; ASession: TRALSMTPSession; const AAddress: StringRAL;
  var ACode: IntegerRAL; var AReply: StringRAL);
begin
  if Pos('@example.com', LowerCase(string(AAddress))) = 0 then
  begin
    ACode := 550;
    AReply := '5.7.1 relay not permitted';
  end;
end;

procedure TDemo.Message(Sender: TObject; ASession: TRALSMTPSession; AEnvelope: TRALSMTPEnvelope;
  AData: TStream; var ACode: IntegerRAL; var AReply: StringRAL);
var
  vInt: Integer;
  vUser: string;
begin
  // runs on the SMTP server's thread: one copy into each recipient's INBOX
  for vInt := 0 to AEnvelope.Recipients.Count - 1 do
  begin
    vUser := LowerCase(Copy(AEnvelope.Recipients[vInt], 1, Pos('@', AEnvelope.Recipients[vInt]) - 1));
    AData.Position := 0;
    GStore.Deliver(StringRAL(vUser), AData);
    WriteLn('smtp: stored a message for ', vUser);
    Flush(Output);
  end;
end;

var
  FDemo: TDemo;
  FSMTP: TRALSMTPServer;
  FIMAP: TRALIMAPServer;
  FMsg: TRALMailMessage;
begin
  FDemo := TDemo.Create;
  GStore := TRALMailStore.Create(nil);
  FSMTP := TRALSMTPServer.Create(nil);
  FIMAP := TRALIMAPServer.Create(nil);
  FMsg := TRALMailMessage.Create;
  try
    // 1. the store: one folder per user; it keeps everything between runs
    GStore.Folder := StringRAL(IncludeTrailingPathDelimiter(GetCurrentDir) + 'mailboxes');

    // 2. SMTP in: mail for @example.com goes into the store (OnMessage)
    FSMTP.Port := EnvPort('RAL_SMTP_PORT', 2525);
    FSMTP.SubmissionPort := 0;
    FSMTP.TLSPort := 0;
    FSMTP.HostName := 'mx.example.com';
    FSMTP.OnRcptTo := FDemo.Rcpt;
    FSMTP.OnMessage := FDemo.Message;
    FSMTP.Active := True;

    // 3. IMAP out: the same store, the user ana with the password "secret" (user
    // names are case-sensitive). Without TLS, PLAIN/LOGIN in clear need
    // AllowPlainAuthWithoutTLS, which is only for this local test
    FIMAP.Port := EnvPort('RAL_IMAP_PORT', 1143);
    FIMAP.TLSPort := 0;
    FIMAP.Store := GStore;
    FIMAP.Users.Add('ana=secret');
    FIMAP.AllowPlainAuthWithoutTLS := True;
    FIMAP.Active := True;

    // 4. a first message in the inbox of ana, as if it had arrived by SMTP
    FMsg.From.Add('bob@elsewhere.org', 'Bob');
    FMsg.Recipients.Add('ana@example.com', 'Ana');
    FMsg.Subject := 'Welcome';
    FMsg.Text := 'Hello Ana, your mailbox is working.';
    GStore.Deliver('ana', FMsg.AsText);
    WriteLn('SMTP on port ', FSMTP.Port, ', IMAP on port ', FIMAP.Port,
      ', user ana / password secret, mailboxes in ', string(GStore.Folder), '. Ctrl+C stops it.');
    Flush(Output);
    while True do
      Sleep(200);
  finally
    FMsg.Free;
    FIMAP.Free;
    FSMTP.Free;
    GStore.Free;
    FDemo.Free;
  end;
end.
