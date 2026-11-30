program RALStorageFormatsExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils, DB,
  {$IFDEF FPC}
  BufDataset,
  {$ELSE}
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,
  {$ENDIF}
  RALStorage, RALStorageJSON, RALStorageBIN, RALStorageCSV, RALStorageBSON,
  RALStorageXML;

// One dataset saved and read back in the five storage formats of PascalRAL
// (packages RALStoragePackage, RALStorageBSONPackage and RALModuleXMLPackage).
// No server and no database: the dataset lives in memory (FireDAC memtable on
// Delphi, TBufDataset on Lazarus).

const
  Formats: array[0..4] of TRALStorageFormat = (rsfJSON, rsfBIN, rsfCSV, rsfBSON, rsfXML);
  FormatNames: array[0..4] of string = ('JSON', 'BIN', 'CSV', 'BSON', 'XML');

{$IFDEF FPC}
type
  { A TBufDataset a storage can open: given only field definitions, as a storage
    loads it, it makes the dataset on its own (what the RAL memtables do too). }
  TMemDataSet = class(TBufDataset)
  protected
    procedure InternalOpen; override;
  end;

procedure TMemDataSet.InternalOpen;
begin
  if (Fields.Count = 0) and (FieldDefs.Count > 0) then
  begin
    CreateDataset; // opens the dataset: this very method runs again, now with fields
    Exit;
  end;
  inherited InternalOpen;
end;
{$ENDIF}

function NewDataSet: TDataSet;
begin
  {$IFDEF FPC}
  Result := TMemDataSet.Create(nil);
  {$ELSE}
  Result := TFDMemTable.Create(nil);
  {$ENDIF}
end;

procedure Fill(ADataSet: TDataSet);
var
  I: Integer;
begin
  ADataSet.FieldDefs.Add('id', ftInteger);
  ADataSet.FieldDefs.Add('name', ftString, 40);
  ADataSet.FieldDefs.Add('price', ftFloat);
  ADataSet.FieldDefs.Add('active', ftBoolean);
  ADataSet.FieldDefs.Add('created', ftDateTime);
  {$IFDEF FPC}
  TMemDataSet(ADataSet).CreateDataset;
  {$ELSE}
  TFDMemTable(ADataSet).CreateDataSet;
  {$ENDIF}
  for I := 1 to 200 do
  begin
    ADataSet.Append;
    ADataSet.FieldByName('id').AsInteger := I;
    ADataSet.FieldByName('name').AsString := 'Product ' + IntToStr(I);
    ADataSet.FieldByName('price').AsFloat := I * 1.25;
    ADataSet.FieldByName('active').AsBoolean := Odd(I);
    ADataSet.FieldByName('created').AsDateTime := EncodeDate(2026, 1, 1) + I;
    ADataSet.Post;
  end;
  ADataSet.First;
end;

var
  Source, Back: TDataSet;
  Link: TRALStorageLink;
  LinkClass: TRALStorageLinkClass;
  Stream: TStream;
  I: Integer;
begin
  Source := NewDataSet;
  try
    Fill(Source);
    WriteLn('Dataset: ', Source.RecordCount, ' records, ', Source.FieldCount, ' fields');
    for I := Low(Formats) to High(Formats) do
    begin
      // 1. take the link class of the format (each storage unit registers its own)
      LinkClass := TRALStorageLink.GetStorageClass(Formats[I]);
      if LinkClass = nil then
      begin
        WriteLn(FormatNames[I], ': not registered');
        Continue;
      end;
      Link := LinkClass.Create(nil);
      Back := NewDataSet;
      try
        // 2. save the dataset to a stream: the bytes are the same ones that travel in DBWare
        Stream := Link.SaveToStream(Source);
        try
          // 3. read them back into an empty dataset: the fields come with the data
          Link.LoadFromStream(Back, Stream);
          Back.First;
          WriteLn(Format('%-5s %7d bytes, back: %d records, first "%s"',
            [FormatNames[I], Stream.Size, Back.RecordCount,
             Back.FieldByName('name').AsString]));
        finally
          Stream.Free;
        end;
      finally
        Back.Free;
        Link.Free;
      end;
    end;
  finally
    Source.Free;
  end;
end.
