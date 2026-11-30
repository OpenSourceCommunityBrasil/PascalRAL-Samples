program ralWSDLExportExample;
{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALRoutes, RALServer, RALInProc, RALXML,
  RALSOAPTypes, RALSOAPModule, RALWSDLExporter;

// The WSDL of a SOAP service written to a file, to hand to whoever builds the
// client. No server runs: the module's operations are what the WSDL describes.

type
  TCalc = class
    procedure Add(ARequest: TRALSOAPRequest; AResponse: TRALSOAPResponse);
    // 1. The service: a module with one operation and its input params
    procedure Build(AModule: TRALSOAPModule);
  end;

procedure TCalc.Add(ARequest: TRALSOAPRequest; AResponse: TRALSOAPResponse);
begin
  // not called: the WSDL only describes the operation
end;

procedure TCalc.Build(AModule: TRALSOAPModule);
var
  vOperation: TRALSOAPOperation;
  vParam: TRALRouteParam;
  vInt: Integer;
begin
  AModule.Domain := '/calc';
  AModule.Namespace := 'urn:calc';
  AModule.ServiceName := 'Calc';
  vOperation := AModule.AddOperation('Add', Add, 'Adds two integers');
  for vInt := 0 to 1 do
  begin
    vParam := TRALRouteParam(vOperation.InputParams.Add);
    vParam.ParamName := Chr(Ord('a') + vInt);
    vParam.ParamType := prtInteger;
    vParam.Required := True;
  end;
end;

var
  Server: TRALInProcServer;
  Module: TRALSOAPModule;
  Calc: TCalc;
  Exporter: TRALWSDLExporter;
  Doc: TRALXMLDocument;
  Nodes: TRALXMLNodeList;
begin
  Server := TRALInProcServer.Create(nil);
  Module := TRALSOAPModule.Create(nil);
  Calc := TCalc.Create;
  Exporter := TRALWSDLExporter.Create;
  Doc := TRALXMLDocument.Create;
  try
    Calc.Build(Module);
    Module.Server := Server;

    // 2. Write the WSDL; the address is where the service will be
    Exporter.SaveToFile(Module, 'http://localhost:8000/calc', 'calc.wsdl');

    // 3. Read it back as XML and look inside
    Doc.LoadFromFile('calc.wsdl');
    WriteLn('calc.wsdl: ', Doc.Root.NodeName, ' of service ', Doc.GetAttribute('/definitions/@name'));
    Nodes := Doc.GetNodes('//portType/operation');
    try
      WriteLn(Nodes.Count, ' operation(s) in the port type; first: ', Nodes[0].GetAttribute('name'));
    finally
      Nodes.Free;
    end;
    WriteLn('address: ', Doc.GetAttribute('//service/port/address/@location'));
  finally
    Doc.Free;
    Exporter.Free;
    Calc.Free;
    Module.Free;
    Server.Free;
  end;
end.
