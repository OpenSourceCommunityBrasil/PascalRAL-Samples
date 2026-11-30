program ralMailVerifierExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALDNS, RALDKIM, RALMailVerifier;

// SPF, DKIM and DMARC of a received message with PascalRAL (package
// RALModuleMailPackage). The verifier classifies two messages kept in files next
// to the program: good.eml (signed by example.com, sent from its own server) and
// forged.eml (claims the same sender, no signature, sent from another address).
// Both would normally be answered by the DNS of example.com; here the resolver
// is a subclass serving a fixed zone, so the example needs no network. Without
// the subclass TRALDNSResolver asks the system's DNS servers.

const
  // the public key that signed good.eml, as published in DNS
  KeyRecord = 'v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAuNJEEgXaToG2nk+Pluo5tus9hvFemHKeZywyd1WxmlAJC7T9AfXzO/cjU3yVzCIa9kktaQghTvoHMfP56m9O9VpWDtBSl0D7j6Xcxz3JgunL/W08IPHwUdp8Q/R0wHDGNTOI+FzOBt3lTy8/UoXiSgRafgSPJZP8T+8YPefFOYFe0ZRwRIDeB7KWrpSXM2t3EoRk498NdLCa7tPmtih4lyX9+sxvUok2IBW7S8FkllYQ3gWny9fksAU5mBssKyELKhjH6YlvcpYveP0xLoT7bsIwQuvUuZyRmmsXmlQSsw8nbJlvW9F1sERqzgzOGPpHe4tSCGhBNSS2v8pbeN1UZwIDAQAB';

type
  TZone = class(TRALDNSResolver)
  public
    function Query(const AName: StringRAL; AType: TRALDNSType): TRALDNSResult; override;
  end;

function TZone.Query(const AName: StringRAL; AType: TRALDNSType): TRALDNSResult;
var
  Text: string;
begin
  Result.Error := '';
  Result.Temporary := False;
  Result.Records := nil;
  Result.RCode := drNoError;
  Text := '';
  if AType = dtTXT then
  begin
    if SameText(string(AName), 'example.com') then
      Text := 'v=spf1 ip4:192.0.2.10 -all'
    else if SameText(string(AName), 'mail._domainkey.example.com') then
      Text := KeyRecord
    else if SameText(string(AName), '_dmarc.example.com') then
      Text := 'v=DMARC1; p=reject';
  end;
  if Text = '' then
    Result.RCode := drNXDomain
  else
  begin
    SetLength(Result.Records, 1);
    Result.Records[0].Name := AName;
    Result.Records[0].Kind := dtTXT;
    Result.Records[0].TTL := 300;
    Result.Records[0].Preference := 0;
    Result.Records[0].Data := StringRAL(Text);
  end;
end;

function FindFile(const AName: string): string;
begin
  Result := AName;
  if not FileExists(Result) then
    Result := ExtractFilePath(ParamStr(0)) + AName;
end;

procedure Classify(AVerifier: TRALMailVerifier; const AFile, AIP, AFrom: string);
var
  Data: TFileStream;
  Res: TRALMailVerifyResult;
  I: Integer;
begin
  Data := TFileStream.Create(FindFile(AFile), fmOpenRead or fmShareDenyWrite);
  Res := TRALMailVerifyResult.Create;
  try
    // 3. the client's address, its HELO, the MAIL FROM and the message
    AVerifier.Verify(StringRAL(AIP), 'mail.example.com', StringRAL(AFrom), Data, Res);
    WriteLn(AFile, ' sent from ', AIP);
    // 4. one verdict per mechanism, then what DMARC advises
    WriteLn('  SPF:   ', string(RALSPFVerdictName(Res.SPF)));
    for I := 0 to Res.DKIM.Count - 1 do
      WriteLn('  DKIM:  ', string(RALDKIMVerdictName(TRALDKIMResult(Res.DKIM[I]).Verdict)),
        ' (d=', string(TRALDKIMResult(Res.DKIM[I]).Domain), ')');
    if Res.DKIM.Count = 0 then
      WriteLn('  DKIM:  no signature');
    WriteLn('  DMARC: ', string(RALDMARCVerdictName(Res.DMARC)), ', reject it: ',
      Res.ShouldReject);
    // 5. the header a server puts in front of the message it stores
    WriteLn('  ', Trim(string(Res.AuthenticationResults)));
  finally
    Res.Free;
    Data.Free;
  end;
end;

var
  Zone: TZone;
  Verifier: TRALMailVerifier;
begin
  Zone := TZone.Create(nil);
  Verifier := TRALMailVerifier.Create(nil);
  try
    try
      // 1. the DNS the verifier asks (leave Resolver empty to use the system's)
      Verifier.Resolver := Zone;
      // 2. the name this server signs its verdicts with
      Verifier.AuthServId := 'mx.example.net';
      Classify(Verifier, 'good.eml', '192.0.2.10', 'ana@example.com');
      Classify(Verifier, 'forged.eml', '203.0.113.66', 'ana@example.com');
    except
      on E: Exception do
        WriteLn(E.ClassName, ': ', E.Message);
    end;
  finally
    Verifier.Free;
    Zone.Free;
  end;
end.
