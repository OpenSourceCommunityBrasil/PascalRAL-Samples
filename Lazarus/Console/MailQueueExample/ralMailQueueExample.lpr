program ralMailQueueExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALTypes, RALTools, RALMailMIME, RALSMTPClient, RALSMTPServer, RALMailQueue;

// A send queue with PascalRAL (package RALModuleMailPackage): TRALMailQueue takes a
// message at once and delivers it in the background, trying again when the server
// is down. A small TRALSMTPServer on port 2525 plays the receiving end, so the
// example runs alone. No TLS, so it runs without OpenSSL.

var
  GLock: TCriticalSection;

// the events run on other threads: one line at a time
procedure Log(const AText: string);
begin
  GLock.Acquire;
  try
    WriteLn(AText);
    Flush(Output);
  finally
    GLock.Release;
  end;
end;

type
  TDemo = class
  public
    Done: TEvent;
    Count: IntegerRAL;
    procedure Delivered(Sender: TObject; const AId: StringRAL; ARecipients: TStrings);
    procedure Bounced(Sender: TObject; const AId, ARecipient: StringRAL;
      ACode: IntegerRAL; const AReply: StringRAL);
  end;

procedure TDemo.Delivered(Sender: TObject; const AId: StringRAL; ARecipients: TStrings);
begin
  Log('queue: delivered to ' + ARecipients.CommaText);
  if RALAtomicInc(Count) = 3 then
    Done.SetEvent;
end;

procedure TDemo.Bounced(Sender: TObject; const AId, ARecipient: StringRAL;
  ACode: IntegerRAL; const AReply: StringRAL);
begin
  Log(Format('queue: %s refused (%d %s)', [string(ARecipient), ACode, string(AReply)]));
end;

var
  FDemo: TDemo;
  FServer: TRALSMTPServer;
  FClient: TRALSMTPClient;
  FQueue: TRALMailQueue;
  FMsg: TRALMailMessage;
  FInt: Integer;
begin
  GLock := TCriticalSection.Create;
  FDemo := TDemo.Create;
  FDemo.Done := TEvent.Create(nil, True, False, '');
  FServer := TRALSMTPServer.Create(nil);
  FClient := TRALSMTPClient.Create(nil);
  FQueue := TRALMailQueue.Create(nil);
  FMsg := TRALMailMessage.Create;
  try
    // the receiving end, with the defaults (the basics of an SMTP server are in MailExample)
    FServer.Port := 2525;
    FServer.SubmissionPort := 0;
    FServer.TLSPort := 0;
    FServer.Active := True;

    // 1. the client that will deliver: plain SMTP to our server
    FClient.Host := '127.0.0.1';
    FClient.Port := 2525;
    FClient.Security := msNone;

    // 2. the queue uses that client; Folder would keep the jobs across restarts
    // (no Folder: in memory); RetryDelay is the wait before a failed try is repeated
    FQueue.Client := FClient;
    FQueue.OnDelivered := FDemo.Delivered;
    FQueue.OnBounced := FDemo.Bounced;
    FQueue.Active := True;

    // 3. Enqueue returns at once; delivery happens on the queue's threads
    FMsg.From.Add('ana@example.com', 'Ana');
    FMsg.Recipients.Add('bob@example.com', 'Bob');
    for FInt := 1 to 3 do
    begin
      FMsg.Subject := StringRAL('Queued ' + IntToStr(FInt));
      FMsg.MessageID := '';
      Log('enqueued job ' + string(FQueue.Enqueue(FMsg)));
    end;

    // 4. OnDelivered and OnBounced report the outcome of each recipient
    if FDemo.Done.WaitFor(10000) = wrSignaled then
      Log('all three messages arrived')
    else
      Log('timeout: ' + IntToStr(FDemo.Count) + ' message(s) arrived');
    FQueue.Active := False;
  finally
    FMsg.Free;
    FQueue.Free;
    FClient.Free;
    FServer.Free;
    FDemo.Done.Free;
    FDemo.Free;
    GLock.Free;
  end;
end.
