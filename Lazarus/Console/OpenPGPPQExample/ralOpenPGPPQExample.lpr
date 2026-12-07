program ralOpenPGPPQExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALMailMIME, RALOpenPGP;

// Signed and encrypted e-mail with a post-quantum OpenPGP key (RFC 9980), with PascalRAL
// (package RALModuleMailPackage). KeyKind pkkEd25519PostQuantum with KeyVersion pkv6 makes
// a key that signs with ML-DSA-65 + Ed25519 and encrypts with ML-KEM-768 + X25519: both
// halves of each must hold, so the message stays safe if either family is broken. GnuPG 2.4
// does not read these keys yet; the other side must be a v6 / RFC 9980 implementation.

var
  FPGP: TRALOpenPGP;
  FCert: TRALPGPCert;
  FMsg, FBack: TRALMailMessage;
  FOut: TMemoryStream;
  FInfo: TRALPGPInfo;
begin
  FPGP := TRALOpenPGP.Create(nil);
  FMsg := TRALMailMessage.Create;
  FBack := TRALMailMessage.Create;
  FOut := TMemoryStream.Create;
  try
    // 1. a new post-quantum key (version 6) in the keyring
    FPGP.KeyVersion := pkv6;
    FPGP.KeyKind := pkkEd25519PostQuantum;
    FCert := FPGP.GenerateKey('Ana <ana@example.com>');
    FPGP.SignerKey := 'ana@example.com';
    WriteLn('Key ', string(FCert.Fingerprint));
    WriteLn('Public key: ', Length(FCert.PublicText), ' characters');

    // 2. the message: from Ana to Ana (to keep the example in one program)
    FMsg.From.Add('ana@example.com', 'Ana');
    FMsg.Recipients.Add('ana@example.com', 'Ana');
    FMsg.Subject := 'Post-quantum OpenPGP test';
    FMsg.Text := 'Signed with ML-DSA and sealed with ML-KEM.';

    // 3. sign and encrypt; every recipient has a version 6 key, so the data is AEAD (SEIPD v2)
    FPGP.SignAndEncrypt(FMsg, FOut);
    FOut.SaveToFile('openpgp-pq.eml');
    WriteLn('Signed and encrypted, ', FOut.Size, ' bytes in openpgp-pq.eml');

    // 4. the receiving side: decrypt and check both signatures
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
