program ralDKIMExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALBase64, RALEd25519, RALMailMIME, RALDKIM;

// DKIM with PascalRAL (package RALModuleMailPackage): the sender signs a message
// with a private key, the receiver checks the signature with the public key that
// the sender's domain publishes in DNS. Both ends run here, with no network: the
// DNS answer is our own key, handed over by OnKeyLookup.

type
  TDemo = class
  public
    Signer: TRALDKIMSigner;
    procedure KeyLookup(Sender: TObject; const ASelector, ADomain: StringRAL;
      var ARecord: StringRAL; var ATemporary: Boolean);
  end;

procedure TDemo.KeyLookup(Sender: TObject; const ASelector, ADomain: StringRAL;
  var ARecord: StringRAL; var ATemporary: Boolean);
begin
  // a real verifier asks DNS for the TXT of <selector>._domainkey.<domain>
  if (ASelector = Signer.Selector) and (ADomain = Signer.Domain) then
    ARecord := Signer.KeyRecord;
end;

function VerdictText(AVerdict: TRALDKIMVerdict): string;
begin
  if AVerdict = dkvPass then
    Result := 'pass'
  else
    Result := 'fail';
end;

procedure Check(AVerifier: TRALDKIMVerifier; const AWhat: string; AData: TStream);
var
  vResults: TList;
  vInt: Integer;
begin
  vResults := TList.Create;
  try
    AVerifier.Verify(AData, vResults);
    if vResults.Count = 0 then
      WriteLn(AWhat, ': no signature');
    for vInt := 0 to vResults.Count - 1 do
    begin
      with TRALDKIMResult(vResults[vInt]) do
        WriteLn(AWhat, ': d=', string(Domain), ' s=', string(Selector), ' ',
          string(Algorithm), ' -> ', VerdictText(Verdict), ' ', string(Reason));
      TRALDKIMResult(vResults[vInt]).Free;
    end;
  finally
    vResults.Free;
  end;
end;

var
  FDemo: TDemo;
  FVerifier: TRALDKIMVerifier;
  FMsg: TRALMailMessage;
  FRaw, FSigned, FTampered: TMemoryStream;
  FSeed, FPublic: TBytes;
  FText: AnsiString;
  FPos: Integer;
begin
  FDemo := TDemo.Create;
  FDemo.Signer := TRALDKIMSigner.Create(nil);
  FVerifier := TRALDKIMVerifier.Create(nil);
  FMsg := TRALMailMessage.Create;
  FRaw := TMemoryStream.Create;
  FSigned := TMemoryStream.Create;
  FTampered := TMemoryStream.Create;
  try
    // 1. the signer: domain, selector and a private key (an Ed25519 one made now;
    // in real use, RSA from PrivateKeyFile)
    RALEd25519GenerateKeyPair(FSeed, FPublic);
    FDemo.Signer.Algorithm := dkaEd25519SHA256;
    FDemo.Signer.Domain := 'example.com';
    FDemo.Signer.Selector := 'q1';
    FDemo.Signer.PrivateKey.Text := string(TRALBase64.Encode(FSeed));

    // 2. the public half goes to DNS as a TXT at q1._domainkey.example.com
    WriteLn('DNS TXT: ', string(FDemo.Signer.KeyRecord));

    // 3. a message, and its DKIM-Signature field (a TRALSMTPClient with DKIM set does
    // this inside Send)
    FMsg.From.Add('ana@example.com', 'Ana');
    FMsg.Recipients.Add('bob@example.com', 'Bob');
    FMsg.Subject := 'Signed hello';
    FMsg.Text := 'Hi Bob, this message is signed.';
    FMsg.SaveToStream(FRaw);
    FRaw.Position := 0;
    FDemo.Signer.SignTo(FRaw, FSigned);

    // 4. the verifier: it finds the key through OnKeyLookup and checks the message
    FVerifier.OnKeyLookup := FDemo.KeyLookup;
    FSigned.Position := 0;
    Check(FVerifier, 'signed message', FSigned);

    // 5. change one byte of the body: the signature no longer matches
    FSigned.Position := 0;
    SetLength(FText, FSigned.Size);
    FSigned.ReadBuffer(FText[1], FSigned.Size);
    FPos := Pos('is signed', FText);
    Move('forged', FText[FPos + 3], 6);
    FTampered.WriteBuffer(FText[1], Length(FText));
    FTampered.Position := 0;
    Check(FVerifier, 'tampered message', FTampered);
  finally
    FTampered.Free;
    FSigned.Free;
    FRaw.Free;
    FMsg.Free;
    FVerifier.Free;
    FDemo.Signer.Free;
    FDemo.Free;
  end;
end.
