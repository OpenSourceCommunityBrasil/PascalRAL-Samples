program RALHttpSysCertExample;

{$APPTYPE CONSOLE}

uses
  Classes, SysUtils,
  RALTypes, RALConsts, RALMIMETypes, RALServer, RALRequest, RALResponse,
  RALSynopseServer, RALHttpSysCert, RALSelfSigned;

// http.sys (the Windows kernel server) does not read a certificate file: it
// serves the one bound to the port in a store of the machine, which "netsh http
// add sslcert" does by hand. Here the program does it: RALSelfSigned makes the
// certificate and RALHttpSysCert imports it and binds it to the port.
// It needs administrator rights, and the URL reserved once with
//   netsh http add urlacl url=https://+:8443/ user=Everyone
// (the basics of a server are in ConsoleApplication). Windows only.

type
  TDemo = class
    procedure Hello(ARequest: TRALRequest; AResponse: TRALResponse);
  end;

procedure TDemo.Hello(ARequest: TRALRequest; AResponse: TRALResponse);
begin
  AResponse.Answer(HTTP_OK, 'hello from http.sys over https', rctTEXTPLAIN);
end;

function HexText(const ABytes: TBytes): string;
var
  vInt: Integer;
begin
  Result := '';
  for vInt := 0 to High(ABytes) do
    Result := Result + IntToHex(ABytes[vInt], 2);
end;

var
  Demo: TDemo;
  Server: TRALSynopseServer;
  Plugin: TRALSelfSignedPlugin;
begin
  Demo := TDemo.Create;
  Server := TRALSynopseServer.Create(nil);
  try
    Server.Mode := smHttpSys;
    Server.Port := 8443;
    Server.CreateRoute('hello', Demo.Hello);
    WriteLn('Bound to port 8443 before: ', HexText(HttpSysBoundThumbprint(8443)));

    // 1. The plugin makes the certificate; with http.sys it imports it into
    //    LocalMachine\My and binds it to the port when the server starts
    Plugin := TRALSelfSignedPlugin.Create(Server);
    Plugin.Server := Server;
    try
      Server.Active := True;
    except
      on E: Exception do
      begin
        WriteLn('Could not bind the certificate (run as administrator): ', E.Message);
        Exit;
      end;
    end;

    // 2. http.sys now serves it: the bound thumbprint is the certificate's SHA-1
    WriteLn('Bound to port 8443 now:    ', HexText(HttpSysBoundThumbprint(8443)));
    WriteLn('Certificate SHA-1:         ', Plugin.FingerprintSHA1);
    WriteLn('Try: https://localhost:8443/hello   Press Enter to stop');
    ReadLn;

    // 3. Leave the machine as it was: remove the binding
    Server.Active := False;
    HttpSysUnbindCertificate(8443);
  finally
    Server.Free;
    Demo.Free;
  end;
end.
