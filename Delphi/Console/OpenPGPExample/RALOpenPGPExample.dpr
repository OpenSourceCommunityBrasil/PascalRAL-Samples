program RALOpenPGPExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALOpenPGP;

// Signed and encrypted e-mail with OpenPGP (PGP/MIME), with PascalRAL (package
// RALModuleMailPackage). The key is made here; in real use, it is the key exported
// from GnuPG (KeyFile). The result is written to openpgp.eml, which a mail program
// with the key can open. No GnuPG needed: the cryptography is RAL's own.

var
  FPGP: TRALOpenPGP;
  FMsg, FBack: TRALMailMessage;
  FOut: TMemoryStream;
  FInfo: TRALPGPInfo;
begin
  FPGP := TRALOpenPGP.Create(nil);
  FMsg := TRALMailMessage.Create;
  FBack := TRALMailMessage.Create;
  FOut := TMemoryStream.Create;
  try
    // 1. a new Ed25519 key (with a Curve25519 subkey for encryption) in the keyring
    FPGP.KeyRing.GenerateEd25519('Ana <ana@example.com>');
    FPGP.SignerKey := 'ana@example.com';

    // 2. the message: from Ana to Ana (to keep the example in one program)
    FMsg.From.Add('ana@example.com', 'Ana');
    FMsg.Recipients.Add('ana@example.com', 'Ana');
    FMsg.Subject := 'OpenPGP test';
    FMsg.Text := 'The contract is attached in the next message.';

    // 3. sign and encrypt; the recipients come from To/Cc/Bcc, looked up in the
    // keyring by e-mail
    FPGP.SignAndEncrypt(FMsg, FOut);
    FOut.SaveToFile('openpgp.eml');
    WriteLn('Signed and encrypted, ', FOut.Size, ' bytes in openpgp.eml');

    // 4. the receiving side: decrypt and check the signature
    FOut.Position := 0;
    FPGP.Open(FOut, FBack, FInfo);
    WriteLn('Opened "', string(FBack.Subject), '": encrypted=', FInfo.Encrypted,
      ' signed=', FInfo.Signed, ' signature valid=', FInfo.SignatureValid,
      ' signer=', string(FInfo.SignerEmail));
  finally
    FOut.Free;
    FBack.Free;
    FMsg.Free;
    FPGP.Free;
  end;
end.
