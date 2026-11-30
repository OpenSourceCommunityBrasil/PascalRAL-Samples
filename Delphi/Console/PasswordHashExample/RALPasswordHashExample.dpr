program RALPasswordHashExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALPassword;

// Password hashes with PascalRAL (package RALCryptoPasswordPackage, pure Pascal, no DLL):
// make a hash, verify a password against it, and notice a hash that is weaker than
// today's settings, to be made again at the next login.

const
  Names: array[TRALPasswordAlgorithm] of string =
    ('Argon2id', 'bcrypt', 'scrypt', 'PBKDF2-SHA256', 'PBKDF2-SHA512');
  Password = 'correct horse battery staple';

function Shorten(const AHash: StringRAL): string;
begin
  Result := string(AHash);
  if Length(Result) > 60 then
    Result := Copy(Result, 1, 57) + '...';
end;

var
  Hasher, Policy: TRALPasswordHasher;
  Algorithm: TRALPasswordAlgorithm;
  Hash, Old: StringRAL;
  Start: TDateTime;
begin
  Hasher := TRALPasswordHasher.Create(nil);
  Policy := TRALPasswordHasher.Create(nil);
  try
    for Algorithm := Low(Algorithm) to rpaPBKDF2SHA256 do
    begin
      // 1. choose the algorithm and make the hash: the salt is random, the result is
      // one text that carries algorithm, cost, salt and hash, ready to be stored
      Hasher.Options.Algorithm := Algorithm;
      Start := Now;
      Hash := Hasher.Hash(StringRAL(Password));
      WriteLn(Names[Algorithm], ' (', Round((Now - Start) * 86400000), ' ms)');
      WriteLn('  ', Shorten(Hash));
      // 2. verify: the hash says how it was made, so any algorithm is checked the same way
      WriteLn('  right password: ', Hasher.Verify(StringRAL(Password), Hash),
        ', wrong password: ', Hasher.Verify('123456', Hash));
    end;

    // 3. today's settings are the Policy (the defaults); a hash made with weaker ones
    // (here bcrypt cost 4) still verifies, and says it is time to make it again:
    // do it at login, when the right password is at hand
    Hasher.Options.Algorithm := rpaBcrypt;
    Hasher.Options.BcryptCost := 4;
    Old := Hasher.Hash(StringRAL(Password));
    WriteLn('Stored hash: ', Shorten(Old));
    WriteLn('  needs rehash: ', Policy.NeedsRehash(Old));
    if Policy.Verify(StringRAL(Password), Old) and Policy.NeedsRehash(Old) then
      Old := Policy.Hash(StringRAL(Password));
    WriteLn('After the login: ', Shorten(Old));
    WriteLn('  needs rehash: ', Policy.NeedsRehash(Old));
  finally
    Policy.Free;
    Hasher.Free;
  end;
end.
