program ralwssecurityexample;

// A SOAP service that asks for the WS-Security UsernameToken, and the client
// that sends it as a digest (the password never travels). Both run in this
// process through the InProc engine, so no port is needed. The basics of a
// server are in ConsoleApplication.

{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ELSE}
  {$APPTYPE CONSOLE}
{$ENDIF}

uses
  Classes, SysUtils,
  RALTypes, RALRequest, RALServer, RALClient, RALInProc, RALXML, RALXMLC14N,
  RALSOAPTypes, RALSOAPModule, RALSOAPClient, RALWSSecurity, RALWSSecurityAuth;

type
  TCalc = class
    procedure Add(ARequest: TRALSOAPRequest; AResponse: TRALSOAPResponse);
    procedure PasswordOf(ARequest: TRALRequest; const AUserName: StringRAL;
      var APassword: StringRAL; var AFound: boolean);
  end;

procedure TCalc.Add(ARequest: TRALSOAPRequest; AResponse: TRALSOAPResponse);
var
  vSum: Integer;
begin
  vSum := StrToInt(string(ARequest.ParamValue('a', '0'))) +
    StrToInt(string(ARequest.ParamValue('b', '0')));
  AResponse.AddResult('AddResult').WithText(StringRAL(IntToStr(vSum)));
  // 3. who logged in: the authenticator filled the identity
  AResponse.AddResult('User').WithText(ARequest.Core.Identity.Name);
end;

// 2. the server asks the application for the password of the user
procedure TCalc.PasswordOf(ARequest: TRALRequest; const AUserName: StringRAL;
  var APassword: StringRAL; var AFound: boolean);
begin
  // a real service reads the user table here
  AFound := (AUserName = 'alice') or (AUserName = 'bob');
  if AUserName = 'alice' then
    APassword := 's3cret'
  else if AUserName = 'bob' then
    APassword := 'b0b-pass';
end;

procedure CallAdd(const AUser, APassword: StringRAL; AType: TRALWSSPasswordType);
var
  vClient: TRALSOAPClient;
  vOp: TRALSOAPClientOperation;
  vAnswer: TRALXMLDocument;
begin
  vClient := TRALSOAPClient.Create(nil);
  try
    vClient.EngineType := 'InProc';
    vClient.BaseURL.Text := 'inproc://calc';
    vClient.ServicePath := '/calc';
    vClient.Namespace := 'urn:calc';
    // 4. the client sends the login in the Security header of the envelope
    vClient.Security.UserName := AUser;
    vClient.Security.Password := APassword;
    vClient.Security.PasswordType := AType;
    vOp := vClient.Operations.Add as TRALSOAPClientOperation;
    vOp.Name := 'Add';
    vOp.Params.AddParam('a', '2');
    vOp.Params.AddParam('b', '3');
    try
      vAnswer := vClient.Call('Add');
      try
        WriteLn(AUser, ': ', vAnswer.GetText('//AddResult'), ' (logged in as ',
          vAnswer.GetText('//User'), ')');
        // 5. what an XML signature hashes: the Body in canonical form
        WriteLn('  canonical Body: ', RALXMLCanonicalize(vAnswer.GetNode('//Body'), xcmExclusive));
      finally
        vAnswer.Free;
      end;
    except
      on E: ERALSOAPFault do
        WriteLn(AUser, ': refused - ', E.Reason);
    end;
  finally
    vClient.Free;
  end;
end;

var
  vCalc: TCalc;
  vServer: TRALInProcServer;
  vModule: TRALSOAPModule;
  vAuth: TRALServerWSSecurityAuth;
begin
  vCalc := TCalc.Create;
  vServer := TRALInProcServer.Create(nil);
  vModule := TRALSOAPModule.Create(nil);
  vAuth := TRALServerWSSecurityAuth.Create(nil);
  try
    vServer.ServerName := 'calc';
    vModule.Domain := '/calc';
    vModule.Namespace := 'urn:calc';
    vModule.AddOperation('Add', vCalc.Add, 'Adds two integers');
    vModule.Server := vServer;

    // 1. the authenticator is a plugin of the server; digest only
    vAuth.OnGetPassword := vCalc.PasswordOf;
    vAuth.PasswordTypes := [wptDigest];
    vServer.Authentication := vAuth;
    vServer.Active := True;

    CallAdd('alice', 's3cret', wptDigest);
    CallAdd('bob', 'b0b-pass', wptDigest);
    CallAdd('alice', 'wrong', wptDigest);
    CallAdd('alice', 's3cret', wptText);  // refused: only the digest is allowed

    vServer.Active := False;
  finally
    vServer.Authentication := nil;
    vAuth.Free;
    vModule.Free;
    vServer.Free;
    vCalc.Free;
  end;
end.
