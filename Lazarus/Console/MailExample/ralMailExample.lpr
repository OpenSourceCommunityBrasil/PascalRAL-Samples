program ralMailExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALTypes, RALMailMIME, RALSMTPClient, RALSMTPServer;

// Sending e-mail by SMTP with PascalRAL (package RALModuleMailPackage). In one
// program, the two ends of the protocol: a TRALSMTPServer on port 2525 that prints
// each message it receives and a TRALSMTPClient that sends one to it.
// No TLS, so it runs without OpenSSL. DKIM signing is in DKIMExample, the send
// queue in MailQueueExample.

type
  TDemo = class
  public
    Done: TEvent;
    procedure Rcpt(Sender: TObject; ASession: TRALSMTPSession; const AAddress: StringRAL;
      var ACode: IntegerRAL; var AReply: StringRAL);
    procedure Message(Sender: TObject; ASession: TRALSMTPSession; AEnvelope: TRALSMTPEnvelope;
      AData: TStream; var ACode: IntegerRAL; var AReply: StringRAL);
  end;

procedure TDemo.Rcpt(Sender: TObject; ASession: TRALSMTPSession; const AAddress: StringRAL;
  var ACode: IntegerRAL; var AReply: StringRAL);
begin
  // only our own domain: a server that accepts any address is an open relay
  if Pos('@example.com', LowerCase(string(AAddress))) = 0 then
  begin
    ACode := 550;
    AReply := '5.7.1 relay not permitted';
  end;
end;

procedure TDemo.Message(Sender: TObject; ASession: TRALSMTPSession; AEnvelope: TRALSMTPEnvelope;
  AData: TStream; var ACode: IntegerRAL; var AReply: StringRAL);
var
  vMsg: TRALMailMessage;
begin
  // runs on the server's connection thread
  vMsg := TRALMailMessage.Create;
  try
    AData.Position := 0;
    vMsg.LoadFromStream(AData);
    WriteLn(Format('server: from <%s> to %s, "%s", %d attachment(s)',
      [string(AEnvelope.From), AEnvelope.Recipients.CommaText, string(vMsg.Subject),
       vMsg.Attachments.Count]));
    Flush(Output);
  finally
    vMsg.Free;
  end;
  Done.SetEvent;
end;

var
  FDemo: TDemo;
  FServer: TRALSMTPServer;
  FClient: TRALSMTPClient;
  FMsg: TRALMailMessage;
  FInt: Integer;
begin
  FDemo := TDemo.Create;
  FDemo.Done := TEvent.Create(nil, True, False, '');
  FServer := TRALSMTPServer.Create(nil);
  FClient := TRALSMTPClient.Create(nil);
  FMsg := TRALMailMessage.Create;
  try
    // 1. the receiving end: only the plain port, no TLS
    FServer.Port := 2525;
    FServer.SubmissionPort := 0;
    FServer.TLSPort := 0;
    FServer.HostName := 'mx.example.com';
    FServer.OnRcptTo := FDemo.Rcpt;
    FServer.OnMessage := FDemo.Message;
    FServer.Active := True;
    WriteLn('SMTP server running on port ', FServer.Port);
    Flush(Output);

    // 2. the sending end: plain SMTP to our server; with a real provider set Host,
    // Port, Security (msStartTLS, msImplicitTLS), UserName and Password
    FClient.Host := '127.0.0.1';
    FClient.Port := 2525;
    FClient.Security := msNone;

    // 3. the message: text, HTML and an attachment, for an accepted and a refused address
    FMsg.From.Add('ana@example.com', 'Ana');
    FMsg.Recipients.Add('bob@example.com', 'Bob');
    FMsg.Recipients.Add('someone@elsewhere.org');
    FMsg.Subject := 'Report for Bob';
    FMsg.Text := 'Hi Bob,' + sLineBreak + 'the report is attached.';
    FMsg.HTML := '<p>Hi <b>Bob</b>,</p><p>the report is attached.</p>';
    with TRALMailAttachment(FMsg.Attachments.Add) do
    begin
      LoadFromText('day;sales' + sLineBreak + 'mon;10' + sLineBreak);
      FileName := 'report.csv';
      ContentType := 'text/csv';
    end;

    // 4. send it and read the server's answer to each recipient
    FClient.Send(FMsg);
    for FInt := 0 to FClient.ResultCount - 1 do
      WriteLn(Format('client: %s -> %d %s', [string(FClient.Results[FInt].Address),
        FClient.Results[FInt].Code, string(FClient.Results[FInt].Reply)]));
    FDemo.Done.WaitFor(5000);
  finally
    FMsg.Free;
    FClient.Free;
    FServer.Free;
    FDemo.Done.Free;
    FDemo.Free;
  end;
end.
