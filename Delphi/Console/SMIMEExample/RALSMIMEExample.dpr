program RALSMIMEExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRSA, RALX509, RALMailMIME, RALSMIME;

// Signed and encrypted e-mail with S/MIME, with PascalRAL (package
// RALModuleMailPackage). The key and the certificate are made here; in real use,
// they are the PFX of a certificate authority (PFXFile, PFXPassword). The result is
// written to smime.eml, which a mail program can open. No OpenSSL needed: the
// cryptography is RAL's own.

var
  FKey: TRALRSAKey;
  FCert: TRALX509Certificate;
  FSMIME: TRALSMIME;
  FMsg, FBack: TRALMailMessage;
  FOut: TMemoryStream;
  FInfo: TRALSMIMEInfo;
begin
  try
    // 1. a 2048-bit RSA key and a certificate for Ana
    WriteLn('Making a 2048-bit RSA key and a certificate (a few seconds)...');
    FKey := TRALRSAKey.Generate(2048);
    FCert := TRALX509Certificate.Create(RALCreateCertificate(FKey, 'Ana', nil,
      Now - 1, Now + 365));
    FSMIME := TRALSMIME.Create(nil);
    FMsg := TRALMailMessage.Create;
    FBack := TRALMailMessage.Create;
    FOut := TMemoryStream.Create;
    try
      FSMIME.Certificate.Text := string(FCert.ToPEM);
      FSMIME.PrivateKey.Text := string(FKey.PrivateKeyPEM);

      // 2. the message: from Ana to Ana (to keep the example in one program)
      FMsg.From.Add('ana@example.com', 'Ana');
      FMsg.Recipients.Add('ana@example.com', 'Ana');
      FMsg.Subject := 'S/MIME test';
      FMsg.Text := 'The contract is attached in the next message.';

      // 3. sign with our key and encrypt for the certificates of the recipients
      FSMIME.SignAndEncrypt(FMsg, [FCert], FOut);
      FOut.SaveToFile('smime.eml');
      WriteLn('Signed and encrypted, ', FOut.Size, ' bytes in smime.eml');

      // 4. the receiving side: decrypt and check the signature against the
      // certificates we trust
      FOut.Position := 0;
      FSMIME.TrustedCertificates.Text := string(FCert.ToPEM);
      FSMIME.Open(FOut, FBack, FInfo);
      WriteLn('Opened "', string(FBack.Subject), '": encrypted=', FInfo.Encrypted,
        ' signed=', FInfo.Signed, ' signature valid=', FInfo.SignatureValid,
        ' trusted=', FInfo.ChainTrusted, ' cipher=', string(FInfo.ContentCipher));
    finally
      FOut.Free;
      FBack.Free;
      FMsg.Free;
      FSMIME.Free;
      FCert.Free;
      FKey.Free;
    end;
  except
    on E: Exception do
      WriteLn(E.ClassName, ': ', E.Message);
  end;
end.
