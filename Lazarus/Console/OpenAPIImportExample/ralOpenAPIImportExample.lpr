program ralOpenAPIImportExample;
{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALOpenAPIImport, RALObjectJSON,
  PetStore in 'PetStore.pas';

// Generates a Pascal unit (classes and a typed client) from an OpenAPI document.
// The same thing the ralopenapi tool does; run it from this folder. PetStore.pas
// is what it wrote the last time, and the program uses it at the end as proof.

var
  Doc: TStringList;
  Output: TStringList;
  Options: TRALOpenAPIImportOptions;
  Pet: TPet;
begin
  Doc := TStringList.Create;
  Output := TStringList.Create;
  try
    // 1. Read the document stored in this folder
    Doc.LoadFromFile('openapi.json');

    // 2. Ask for the unit: its name is the one the file will have
    Options := RALOpenAPIOptions('PetStore');
    Output.Text := RALOpenAPIToPascal(StringRAL(Doc.Text), Options);

    // 3. Save it: add it to your project, with PascalRAL and RALModuleObjectsPackage
    Output.SaveToFile('PetStore.pas');
    WriteLn('PetStore.pas: ', Output.Count, ' lines');

    // 4. The generated classes are ready to use
    Pet := TPet.Create;
    try
      Pet.Id := 7;
      Pet.Name := 'Rex';
      Pet.Category.Name := 'dog';
      WriteLn(TRALObjectJSON.ToText(Pet));
    finally
      Pet.Free;
    end;
  finally
    Output.Free;
    Doc.Free;
  end;
end.
