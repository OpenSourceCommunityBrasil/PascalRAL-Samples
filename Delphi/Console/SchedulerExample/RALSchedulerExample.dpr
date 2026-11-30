program RALSchedulerExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALScheduler;

// Scheduled jobs with PascalRAL (package RALHostingPackage): TRALScheduler runs jobs by
// cron expression or every N milliseconds, each run on a thread of its own. Here it runs
// on its own (Active); linked to a server (Scheduler.Server) it would start and stop with it.

type
  TDemo = class
  public
    Lock: TCriticalSection;
    procedure Say(const AText: string);
    procedure Pulse(AJob: TRALScheduledJob);
    procedure Even(AJob: TRALScheduledJob);
    procedure Broken(AJob: TRALScheduledJob);
    procedure Failed(AJob: TRALScheduledJob; AError: Exception);
  end;

procedure TDemo.Say(const AText: string);
begin
  Lock.Acquire;
  try
    WriteLn(AText);
    Flush(Output);
  finally
    Lock.Release;
  end;
end;

procedure TDemo.Pulse(AJob: TRALScheduledJob);
begin
  Say('pulse (run ' + IntToStr(AJob.RunCount) + ')');
end;

procedure TDemo.Even(AJob: TRALScheduledJob);
begin
  Say('cron job ran');
end;

procedure TDemo.Broken(AJob: TRALScheduledJob);
begin
  raise Exception.Create('the report failed');
end;

procedure TDemo.Failed(AJob: TRALScheduledJob; AError: Exception);
begin
  // runs on the job's thread; the other jobs are not affected
  Say('error in ' + AJob.Name + ': ' + AError.Message);
end;

var
  FDemo: TDemo;
  FScheduler: TRALScheduler;
begin
  FDemo := TDemo.Create;
  FDemo.Lock := TCriticalSection.Create;
  FScheduler := TRALScheduler.Create(nil);
  try
    // 1. a job every N milliseconds; RunOnStart runs it once as soon as the scheduler starts
    FScheduler.Jobs.AddInterval('pulse', 1500, FDemo.Pulse).RunOnStart := True;

    // 2. a job by cron expression: 5 fields (minute..weekday) or 6 with the seconds first
    FScheduler.Jobs.AddJob('even', '*/2 * * * * *', FDemo.Even);
    FDemo.Say('cron "*/2 * * * * *" is valid: ' +
      BoolToStr(TRALCronExpression.IsValid('*/2 * * * * *'), True));

    // 3. a job that raises: OnError hears it and the scheduler goes on
    FScheduler.Jobs.AddInterval('report', 3000, FDemo.Broken);
    FScheduler.OnError := FDemo.Failed;

    // 4. start; Active := False waits for the runs in progress
    FScheduler.Active := True;
    Sleep(5200);
    FScheduler.Active := False;
    FDemo.Say('pulse ran ' + IntToStr(FScheduler.Jobs[0].RunCount) + ' times');
  finally
    FScheduler.Free;
    FDemo.Lock.Free;
    FDemo.Free;
  end;
end.
