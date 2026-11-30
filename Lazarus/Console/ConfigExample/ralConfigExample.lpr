program ralConfigExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, TypInfo,
  RALServer, RALInProc, RALConfig;

// External configuration with PascalRAL (package RALHostingPackage): TRALConfig joins
// defaults, a file, environment variables and the command line (the last one wins) and
// applies the keys to the published properties of a component. No port is opened.

procedure SaveText(const AFile, AText: string);
var
  vList: TStringList;
begin
  vList := TStringList.Create;
  try
    vList.Text := AText;
    vList.SaveToFile(AFile);
  finally
    vList.Free;
  end;
end;

procedure Show(AConfig: TRALConfig; const AKey: string);
begin
  WriteLn(Format('%-12s = %-10s from %s', [AKey, AConfig.SafeValue(AKey),
    GetEnumName(TypeInfo(TRALConfigSource), Ord(AConfig.SourceOf(AKey)))]));
end;

var
  FConfig: TRALConfig;
  FServer: TRALServer;
  FFile: string;
begin
  FFile := ExpandFileName('config.json');
  SaveText(FFile, '{"Server": {"Port": 8080}, "Db": {"Host": "localhost", "Password": "s3cret"}}');
  FConfig := TRALConfig.Create(nil);
  FServer := TRALInProcServer.Create(nil);
  try
    // 1. defaults: the lowest layer
    FConfig.SetDefault('Server.Port', '8000');
    FConfig.SetDefault('Db.Port', '5432');

    // 2. the file (.json, .ini or .env, by the extension); then the environment
    //    (RAL_SERVER__PORT is Server.Port) and the command line (--Server.Port=9091)
    FConfig.FileName := FFile;
    FConfig.Load;

    // 3. read a key, and say where its value came from
    Show(FConfig, 'Server.Port');
    Show(FConfig, 'Db.Host');
    Show(FConfig, 'Db.Port');
    // 4. SafeValue hides what looks like a secret: use it in logs
    Show(FConfig, 'Db.Password');

    // 5. Bind applies the keys of a prefix to the published properties of a component
    FConfig.Bind(FServer, 'Server');
    WriteLn('FServer.Port after Bind: ', FServer.Port);
  finally
    FServer.Free;
    FConfig.Free;
    DeleteFile(FFile);
  end;
end.
