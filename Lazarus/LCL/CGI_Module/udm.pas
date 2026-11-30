unit udm;

// CGI: the web server (Apache, IIS) starts this program once per request and
// talks to it through environment variables and stdin/stdout, so the program
// must write nothing else to the console. The basics of a server are in the
// ConsoleApplication example.

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils,
  RALConsts, RALMIMETypes, RALRequest, RALResponse,
  // 1. the engine: the CGI server is the component on the data module
  RALCGIServer;

type

  { Tdm }

  Tdm = class(TDataModule)
    CGIServer: TRALCGIServer;
    procedure DataModuleCreate(Sender: TObject);
  private
    procedure Test(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

var
  dm: Tdm;

implementation

{$R *.lfm}

{ Tdm }

procedure Tdm.DataModuleCreate(Sender: TObject);
begin
  // 2. a route links a path to a handler, as in any server
  CGIServer.CreateRoute('teste', @Test);
  // 3. Start answers the request this process was started for and returns;
  //    there is no port to listen on
  CGIServer.Start;
end;

procedure Tdm.Test(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'RAL CGI Tester Lazarus', rctTEXTPLAIN);
end;

end.
