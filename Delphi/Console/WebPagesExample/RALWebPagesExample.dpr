program RALWebPagesExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, SyncObjs,
  {$IFDEF FPC}RALfpHTTPServer, RALfpHTTPClient,{$ELSE}RALIndyServer, RALIndyClient,{$ENDIF}
  RALTypes, RALServer, RALRequest, RALResponse, RALClient, RALParams,
  RALTemplate, RALViewModule, RALHtmx;

// Pages are routes that render a template: TRALViewModule binds a route to a Mustache
// template and a handler fills the data. HTMX (a script that swaps parts of a page
// with the HTML a server answers) gets only the fragment, without the layout. The
// basics of a server are in ConsoleApplication. Run it with --serve to open
// http://localhost:8000/ in a browser (the page loads htmx from a CDN).

const
  LAYOUT_HTML =
    '<!DOCTYPE html><html><head><meta charset="utf-8"><title>RAL pages</title>' +
    '<script src="https://unpkg.com/htmx.org@2.0.4"></script></head>' +
    '<body>{{$content}}{{/content}}</body></html>';
  LIST_HTML = '<ul id="list">{{#items}}<li>{{.}}</li>{{/items}}</ul>';
  INDEX_HTML =
    '<h1>Todo list</h1>{{>list}}' +
    // hx-post sends the form; the answer (only the list) replaces #list
    '<form hx-post="/items" hx-target="#list" hx-swap="outerHTML">' +
    '<input name="item" placeholder="new item"><button>Add</button></form>';

type
  TApp = class
  public
    Lock: TCriticalSection;
    Items: TStringList;
    procedure Page(Sender: TObject; ARequest: TRALRequest; AResponse: TRALResponse;
      AContext: TRALViewContext; var ARender: boolean);
  end;

// the handler of both views; it runs on server threads, hence the lock
procedure TApp.Page(Sender: TObject; ARequest: TRALRequest; AResponse: TRALResponse;
  AContext: TRALViewContext; var ARender: boolean);
var
  vParam: TRALParam;
  vCopy: TStringList;
begin
  vCopy := TStringList.Create;
  Lock.Enter;
  try
    vParam := ARequest.Params.Get['item'];
    if (ARequest.Method = amPOST) and (vParam <> nil) and (Trim(string(vParam.AsString)) <> '') then
    begin
      Items.Add(Trim(string(vParam.AsString)));
      // 4. a response header HTMX turns into an event of the page
      TRALHtmx.TriggerEvent(AResponse, 'itemAdded');
    end;
    vCopy.Assign(Items);
  finally
    Lock.Leave;
  end;
  // AddOwned: the template reads the list, then frees it
  AContext.AddOwned('items', vCopy);
end;

// the probe: what a browser (or, with HX-Request, HTMX) gets from a route
procedure Probe(AClient: TRALClient; const AWhat, ARoute: string; AHtmx: Boolean);
var
  vResp: TRALResponse;
begin
  AClient.Request.Clear;
  if AHtmx then
  begin
    AClient.Request.AddHeader('HX-Request', 'true');
    AClient.Request.AddField('item', 'walk the dog');
  end;
  vResp := nil;
  if AHtmx then
    AClient.Post(StringRAL(ARoute), vResp)
  else
    AClient.Get(StringRAL(ARoute), vResp);
  try
    WriteLn(AWhat, ' -> ', vResp.StatusCode, ' ', string(vResp.ResponseText));
    if vResp.GetHeader('HX-Trigger') <> '' then
      WriteLn('   HX-Trigger: ', string(vResp.GetHeader('HX-Trigger')));
  finally
    vResp.Free;
  end;
end;

var
  vApp: TApp;
  vServer: TRALServer;
  vEngine: TRALMustacheEngine;
  vViews: TRALViewModule;
  vClient: TRALClient;
  vRoute: TRALViewRoute;
begin
  vApp := TApp.Create;
  vApp.Lock := TCriticalSection.Create;
  vApp.Items := TStringList.Create;
  vApp.Items.Add('buy milk');
  vServer := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  vEngine := TRALMustacheEngine.Create(nil);
  vViews := TRALViewModule.Create(nil);
  vClient := TRALClient.Create(nil);
  try
    // 1. the templates (added in code here; TemplateRoot would read files) and the
    //    layout every full page goes into
    vEngine.AddTemplate('layout', LAYOUT_HTML);
    vEngine.AddTemplate('list', LIST_HTML);
    vEngine.AddTemplate('index', INDEX_HTML);
    vEngine.Layout := 'layout';

    // 2. the views: route, template and the handler that fills the data
    vViews.Server := vServer;
    vViews.Engine := vEngine;
    vViews.CreateView('/', 'index', vApp.Page);
    vRoute := vViews.CreateView('/items', 'list', vApp.Page);
    vRoute.AllowedMethods := [amPOST];
    vServer.Port := 8000;
    vServer.Active := True;
    WriteLn('Pages at http://localhost:8000/');

    vClient.EngineType := {$IFDEF FPC}'fpHTTP'{$ELSE}'Indy'{$ENDIF};
    vClient.BaseURL.Text := 'http://127.0.0.1:8000';

    // 3. a browser asks for the page: layout, list and form
    Probe(vClient, 'GET /', '', False);
    // HTMX adds HX-Request: the answer is only the list, no layout
    Probe(vClient, 'POST /items (HTMX)', 'items', True);

    if ParamStr(1) = '--serve' then
    begin
      WriteLn('Press ENTER to finish');
      ReadLn;
    end;
    vServer.Active := False;
  finally
    vClient.Free;
    vViews.Free;
    vEngine.Free;
    vServer.Free;
    vApp.Items.Free;
    vApp.Lock.Free;
    vApp.Free;
  end;
end.
