program ralEventBusExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  RALEventBus;

// The event bus with PascalRAL (package RALModuleEventBusPackage): a part of the program
// publishes an event on a topic and every part subscribed to it reacts, without either
// knowing the other. Topics are like MQTT's: levels split by "/", "+" is one level and
// "#" is the rest. No server is needed: the bus is in the process.

type
  TDemo = class
  public
    Lock: TCriticalSection;
    procedure Say(const AText: string);
    procedure Invoice(Sender: TObject; AEvent: TRALEvent);
    procedure Stock(Sender: TObject; AEvent: TRALEvent);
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

procedure TDemo.Invoice(Sender: TObject; AEvent: TRALEvent);
begin
  Say('  invoice heard ' + string(AEvent.Topic) + ': ' + AEvent.Text);
end;

procedure TDemo.Stock(Sender: TObject; AEvent: TRALEvent);
begin
  Say('  stock heard ' + string(AEvent.Topic) + ': ' + AEvent.Text);
end;

var
  FDemo: TDemo;
  FBus: TRALEventBus;
  FId: Integer;
begin
  FDemo := TDemo.Create;
  FDemo.Lock := TCriticalSection.Create;
  FBus := TRALEventBus.Create(nil);
  try
    // 1. subscribe to a topic filter: "order/#" is order and everything below it
    FId := FBus.Subscribe('order/#', FDemo.Invoice);
    // "+" is exactly one level
    FBus.Subscribe('order/+/shipped', FDemo.Stock);

    // 2. publish: the answer is how many subscribers got it
    FDemo.Say('publish order/created -> ' + IntToStr(FBus.Publish('order/created', '{"id":1}')));
    FDemo.Say('publish order/7/shipped -> ' +
      IntToStr(FBus.Publish('order/7/shipped', '{"id":7}')));
    FDemo.Say('publish customer/created -> ' + IntToStr(FBus.Publish('customer/created', '{}')));

    // 3. Unsubscribe takes the number Subscribe gave
    FBus.Unsubscribe(FId);
    FDemo.Say('after Unsubscribe: order/created -> ' + IntToStr(FBus.Publish('order/created')));

    // 4. edSync (default) runs the handlers before Publish returns; edAsync runs them on
    //    threads of the bus, each subscriber getting its events in order
    FBus.Delivery := edAsync;
    FBus.Subscribe('order/#', FDemo.Invoice);
    FBus.Publish('order/created', '{"id":2}');
    FDemo.Say('published; the handler runs on its own thread');
    FBus.WaitIdle;
  finally
    FBus.Free;
    FDemo.Lock.Free;
    FDemo.Free;
  end;
end.
