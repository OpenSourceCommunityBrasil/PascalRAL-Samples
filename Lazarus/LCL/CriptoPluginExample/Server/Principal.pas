unit Principal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls,

  RALServer, RALRequest, RALResponse, RALConsts, RALMIMETypes, RALTypes,
  RALfpHTTPServer,
  // TRALCriptoPlugin
  RALContent;

type
  TfPrincipal = class(TForm)
    lInfo: TLabel;
    Server: TRALfpHttpServer;
    // 1. The plugin is a component of the form (see the .lfm): Server is the
    // server it guards and Key is the key shared with the clients.
    CriptoPlugin: TRALCriptoPlugin;
    procedure FormCreate(Sender: TObject);
  private
    procedure Echo(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

var
  fPrincipal: TfPrincipal;

implementation

{$R *.lfm}

procedure TfPrincipal.FormCreate(Sender: TObject);
begin
  // The basics of a server are in ConsoleApplication.
  // 2. A route like any other: it needs no code for the cipher
  Server.CreateRoute('echo', @Echo).Allow([amPOST]);
  Server.Start;
end;

procedure TfPrincipal.Echo(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  // 3. The handler reads the body already decrypted and what it answers goes out
  // encrypted. A body in clear never gets here: the plugin answers 415
  // (Required is on).
  AResponse.Answer(HTTP_OK, 'the server read: ' + ARequest.RequestText, rctTEXTPLAIN);
end;

end.
