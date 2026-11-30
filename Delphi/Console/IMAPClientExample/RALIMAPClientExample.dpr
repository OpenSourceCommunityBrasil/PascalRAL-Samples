program RALIMAPClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALSMTPClient, RALIMAPClient;

// Reading a mailbox by IMAP with PascalRAL (package RALModuleMailPackage). It
// connects to the MailboxServerExample, which must be running. Settings by
// environment: RAL_IMAP_HOST and RAL_IMAP_PORT (default 127.0.0.1:1143),
// RAL_IMAP_USER and RAL_IMAP_PASSWORD (default ana / secret).

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  FReader: TRALIMAPClient;
  FMsg: TRALMailMessage;
  FUIDs: TStringList;
  FInt: Integer;
begin
  FReader := TRALIMAPClient.Create(nil);
  FMsg := TRALMailMessage.Create;
  FUIDs := TStringList.Create;
  try
    try
      // 1. where the mailbox is and who reads it. msNone and the plain login are
      // only for this local test; on the internet use msImplicitTLS (port 993) or
      // msStartTLS and leave AllowPlainAuthWithoutTLS off
      FReader.Host := StringRAL(Env('RAL_IMAP_HOST', '127.0.0.1'));
      FReader.Port := StrToInt(Env('RAL_IMAP_PORT', '1143'));
      FReader.Security := msNone;
      FReader.AllowPlainAuthWithoutTLS := True;
      FReader.UserName := StringRAL(Env('RAL_IMAP_USER', 'ana'));
      FReader.Password := StringRAL(Env('RAL_IMAP_PASSWORD', 'secret'));

      // 2. Select connects, logs in and opens a mailbox
      FReader.Select('INBOX');
      WriteLn(Format('INBOX has %d message(s)', [FReader.Exists]));

      // 3. Search returns the UIDs (numbers that stay the same between sessions);
      // FetchMessage downloads one without removing it from the server
      FReader.Search('ALL', FUIDs);
      for FInt := 0 to FUIDs.Count - 1 do
      begin
        FMsg.Clear;
        FReader.FetchMessage(StrToInt(FUIDs[FInt]), FMsg);
        WriteLn(Format('UID %s "%s" from %s: %s', [FUIDs[FInt], string(FMsg.Subject),
          string(FMsg.From[0].Address), Trim(string(FMsg.Text))]));
      end;

      // 4. mark the first one as read and move the last to a mailbox called Archive
      if FUIDs.Count >= 1 then
        FReader.SetFlags([StrToInt(FUIDs[0])], '\Seen');
      if FUIDs.Count >= 2 then
      begin
        try
          FReader.CreateMailbox('Archive');
        except
          on E: ERALIMAPError do
            WriteLn('Archive: ', E.Message);
        end;
        FReader.Move([StrToInt(FUIDs[FUIDs.Count - 1])], 'Archive');
        WriteLn(Format('Moved UID %s to Archive; INBOX now has %d',
          [FUIDs[FUIDs.Count - 1], FReader.Exists]));
      end;
      FReader.Disconnect;
    except
      on E: Exception do
        WriteLn('Could not read the mailbox (is MailboxServerExample running?): ', E.Message);
    end;
  finally
    FUIDs.Free;
    FMsg.Free;
    FReader.Free;
  end;
end.
