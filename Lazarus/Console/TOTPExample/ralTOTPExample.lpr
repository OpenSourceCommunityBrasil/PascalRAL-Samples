program ralTOTPExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALKeyValueStore, RALOTP;

// TOTP, the 6-digit code of the authenticator apps: a secret shared once, and a
// code that changes every 30 seconds. There is no server here; the code is
// checked wherever the login is (see JWTAuthExample).

var
  Totp: TRALTOTP;
  Store: TRALMemoryStore;
  Secret, Code: StringRAL;
begin
  Totp := TRALTOTP.Create;
  Store := TRALMemoryStore.Create(nil);
  try
    Totp.Issuer := 'RAL Example';

    // 1. A secret for the user, and the otpauth:// address the app reads as a QR code
    Secret := Totp.NewSecret;
    WriteLn('secret: ', Secret);
    WriteLn('address: ', Totp.URI('ana', Secret));

    // 2. The code of this moment (the app computes the same from the secret)
    Code := Totp.Code(Secret);
    WriteLn('code now: ', Code);

    // 3. The server checks it with the same secret; a wrong one is refused
    WriteLn('right code: ', Totp.Verify(Secret, Code));
    WriteLn('wrong code: ', Totp.Verify(Secret, '000000'));

    // 4. The clock of the phone may differ a little: the code of the last period
    // still passes (Window), the one of two minutes ago does not
    WriteLn('30 seconds ago: ', Totp.Verify(Secret, Totp.Code(Secret, RALUnixNow - 30)));
    WriteLn('2 minutes ago: ', Totp.Verify(Secret, Totp.Code(Secret, RALUnixNow - 120)));

    // 5. With a Store and the user, a code is worth once: it cannot be replayed
    Totp.Store := Store;
    Code := Totp.Code(Secret);
    WriteLn('first use: ', Totp.Verify(Secret, Code, 'ana'));
    WriteLn('same code again: ', Totp.Verify(Secret, Code, 'ana'));
  finally
    Totp.Store := nil;
    Store.Free;
    Totp.Free;
  end;
end.
