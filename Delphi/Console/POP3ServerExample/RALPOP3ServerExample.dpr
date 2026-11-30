program RALPOP3ServerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALMailStore, RALPOP3Server;

// A mailbox served by POP3 with PascalRAL (package RALModuleMailPackage).
// The mail store keeps the messages in a folder; the POP3 server hands them to
// any POP3 client (run POP3ClientExample against it). The port comes from
// RAL_POP3_PORT (default 1110). No TLS, so no OpenSSL is needed; in real use
// fill POP3.SSL.CertFile/KeyFile and set POP3.SSL.Enabled.

var
  Store: TRALMailStore;
  POP3: TRALPOP3Server;
  Msg: TRALMailMessage;
  Port: string;
begin
  Store := TRALMailStore.Create(nil);
  POP3 := TRALPOP3Server.Create(nil);
  Msg := TRALMailMessage.Create;
  try
    // 1. the store: one folder per user, one file per message
    Store.Folder := StringRAL(IncludeTrailingPathDelimiter(GetCurrentDir) + 'mailboxes');
    // 2. put a message in the inbox of "ana" (an SMTP server would do this on arrival)
    Msg.From.Add('bob@example.org', 'Bob');
    Msg.Recipients.Add('ana@example.com', 'Ana');
    Msg.Subject := 'Your order was shipped';
    Msg.Text := 'Hello Ana, order 1234 left the warehouse today.';
    Store.Deliver('ana', Msg.AsText);
    // 3. the POP3 server reads the store; the user ana has the password "secret"
    POP3.Store := Store;
    POP3.Users.Add('ana=secret');
    Port := GetEnvironmentVariable('RAL_POP3_PORT');
    if Port <> '' then
      POP3.Port := StrToInt(Port)
    else
      POP3.Port := 1110;
    POP3.TLSPort := 0;
    // only for this demo without TLS: USER/PASS in clear
    POP3.AllowPlainAuthWithoutTLS := True;
    // 4. start it
    POP3.Active := True;
    WriteLn('POP3 server on port ', POP3.Port, ', user ana / password secret, store in ',
      string(Store.Folder), '. Ctrl+C stops it.');
    Flush(Output);
    while True do
      Sleep(200);
  finally
    Msg.Free;
    POP3.Free;
    Store.Free;
  end;
end.
