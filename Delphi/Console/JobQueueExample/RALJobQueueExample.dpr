program RALJobQueueExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes, SyncObjs,
  RALJobStore, RALJobQueue;

// A persistent job queue with PascalRAL (package RALHostingJobQueuePackage): each job is a
// file in the "jobs" folder, so if the process dies the jobs still waiting (and the attempts
// already made) are there when a queue is created again on the same folder. Delivery is at
// least once: a handler that must not repeat checks AJob.Id. The program leaves when the
// queue is empty.

type
  TDemo = class
  private
    FQueue: TRALJobQueue;
    FLock: TCriticalSection;
    // the events run on the worker threads: all output goes through here
    procedure Log(const AText: string);
    procedure Email(Sender: TObject; AJob: TRALJob);
    procedure Unstable(Sender: TObject; AJob: TRALJob);
    procedure Permanent(Sender: TObject; AJob: TRALJob);
    procedure Done(Sender: TObject; AJob: TRALJob);
    procedure Failed(Sender: TObject; AJob: TRALJob; AWillRetry: Boolean);
    procedure Dead(Sender: TObject; AJob: TRALJob);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Run;
  end;

constructor TDemo.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  FQueue := TRALJobQueue.Create(nil);
  // 1. where the jobs live, how many workers, how many attempts and the wait between them
  FQueue.Folder := ExtractFilePath(ParamStr(0)) + 'jobs';
  FQueue.Workers := 2;
  FQueue.MaxAttempts := 4;
  FQueue.RetryDelay := 500;
  FQueue.PollInterval := 200;
  // 2. a handler per kind of job
  FQueue.Handlers.AddHandler('email', Email);
  FQueue.Handlers.AddHandler('unstable', Unstable);
  FQueue.Handlers.AddHandler('permanent', Permanent);
  // 3. events: a job finished, an attempt failed, a job gave up
  FQueue.OnJobDone := Done;
  FQueue.OnJobFailed := Failed;
  FQueue.OnJobDead := Dead;
end;

destructor TDemo.Destroy;
begin
  FQueue.Free;
  FLock.Free;
  inherited Destroy;
end;

procedure TDemo.Log(const AText: string);
begin
  FLock.Enter;
  try
    WriteLn(AText);
    Flush(Output);
  finally
    FLock.Leave;
  end;
end;

procedure TDemo.Email(Sender: TObject; AJob: TRALJob);
begin
  Log('[email] sending to ' + string(AJob.Payload));
end;

procedure TDemo.Unstable(Sender: TObject; AJob: TRALJob);
begin
  // an exception fails the attempt and schedules the next: attempts 1 and 2 fail, 3 passes
  Log('[unstable] attempt ' + IntToStr(AJob.Attempts));
  if AJob.Attempts < 3 then
    raise Exception.Create('server unavailable');
end;

procedure TDemo.Permanent(Sender: TObject; AJob: TRALJob);
begin
  // an error with no cure goes straight to the dead jobs, with no more attempts
  Log('[permanent] attempt ' + IntToStr(AJob.Attempts));
  AJob.GiveUp('550 no such mailbox');
end;

procedure TDemo.Done(Sender: TObject; AJob: TRALJob);
begin
  Log('  -> done: ' + string(AJob.Name) + ' (attempts: ' + IntToStr(AJob.Attempts) + ')');
end;

procedure TDemo.Failed(Sender: TObject; AJob: TRALJob; AWillRetry: Boolean);
begin
  Log('  -> failed: ' + string(AJob.Name) + ', will retry: ' + BoolToStr(AWillRetry, True) +
    ', error "' + string(AJob.LastError) + '"');
end;

procedure TDemo.Dead(Sender: TObject; AJob: TRALJob);
begin
  Log('  -> dead: ' + string(AJob.Name));
end;

procedure TDemo.Run;
var
  vWait: Integer;
begin
  // 4. Enqueue works with the queue stopped: the jobs wait on disk. The third
  //    argument is a delay in ms; EnqueueAt takes a date and time
  FQueue.Enqueue('email', 'ana@example.com');
  FQueue.Enqueue('email', 'bia@example.com', 1500);
  FQueue.EnqueueAt('email', 'caio@example.com', Now + 2 / 86400);
  FQueue.Enqueue('unstable', '');
  FQueue.Enqueue('permanent', '');

  // 5. Active starts the workers; wait until nothing is ready or running
  FQueue.Active := True;
  vWait := 0;
  while (vWait < 200) and ((FQueue.Count(jsReady) + FQueue.Count(jsLeased) > 0) or
    (FQueue.RunningCount > 0)) do
  begin
    Sleep(100);
    Inc(vWait);
  end;

  // 6. the dead jobs stay for inspection (Requeue / RequeueAll try them again)
  Log('queue empty; dead jobs: ' + IntToStr(FQueue.Count(jsDead)));
  FQueue.PurgeDead;
  FQueue.Active := False;
end;

var
  FDemo: TDemo;
begin
  FDemo := TDemo.Create;
  try
    FDemo.Run;
  finally
    FDemo.Free;
  end;
end.
