program ralPOP3ClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALSMTPClient, RALPOP3Client;

// Listing and downloading mail by POP3 with PascalRAL (package RALModuleMailPackage).
// Run POP3ServerExample first: this program connects to it (RAL_POP3_HOST and
// RAL_POP3_PORT, default 127.0.0.1:1110; RAL_POP3_USER and RAL_POP3_PASSWORD
// default to the server example's ana / secret) and downloads what is there.

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  POP3: TRALPOP3Client;
  Msg: TRALMailMessage;
  UIDs: TStringList;
  Count, I: IntegerRAL;
  Size: Int64;
begin
  POP3 := TRALPOP3Client.Create(nil);
  Msg := TRALMailMessage.Create;
  UIDs := TStringList.Create;
  try
    // 1. where the mailbox is and who reads it (no TLS: only for this local demo)
    POP3.Host := StringRAL(Env('RAL_POP3_HOST', '127.0.0.1'));
    POP3.Port := StrToInt(Env('RAL_POP3_PORT', '1110'));
    POP3.Security := msNone;
    POP3.UserName := StringRAL(Env('RAL_POP3_USER', 'ana'));
    POP3.Password := StringRAL(Env('RAL_POP3_PASSWORD', 'secret'));
    try
      // 2. how many messages and how many bytes (the first call connects and logs in)
      POP3.Stat(Count, Size);
      WriteLn('The mailbox has ', Count, ' message(s), ', Size, ' bytes.');
      // 3. UIDL: ids that last between sessions, to not download the same one twice
      POP3.UIDL(UIDs);
      // 4. download each one, then mark it for deletion
      for I := 1 to Count do
      begin
        Msg.Clear;
        POP3.Retrieve(I, Msg);
        WriteLn('#', I, ' [', UIDs.ValueFromIndex[I - 1], '] "', string(Msg.Subject), '" from ',
          string(Msg.From[0].Address), ': ', Trim(string(Msg.Text)));
        POP3.Delete(I);
      end;
      // 5. only the Disconnect (QUIT) makes the server delete what was marked
      POP3.Disconnect;
      WriteLn('Done: downloaded and deleted ', Count, ' message(s).');
    except
      on E: Exception do
      begin
        WriteLn('Could not read the mailbox (is POP3ServerExample running?): ', E.Message);
        ExitCode := 0;
      end;
    end;
  finally
    UIDs.Free;
    Msg.Free;
    POP3.Free;
  end;
end.
