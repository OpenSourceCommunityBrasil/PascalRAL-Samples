program RALXMLExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALXMLWriter, RALXMLReader, RALXML;

// The XML of PascalRAL (package RALModuleXMLPackage, pure Pascal, the same on every
// compiler): a writer that streams, a reader that pulls token by token without
// building a tree, and a DOM that answers paths.

const
  Skus: array[0..2] of string = ('A1', 'B2', 'C3');
  Prices: array[0..2] of string = ('9.90', '19.50', '4.25');

function WriteOrder: StringRAL;
var
  Stream: TMemoryStream;
  Writer: TRALXMLWriter;
  I: Integer;
begin
  Stream := TMemoryStream.Create;
  try
    Writer := TRALXMLWriter.Create(Stream, True);
    try
      // 1. write: the elements go to the stream as they are started and ended
      Writer.WriteDeclaration;
      Writer.StartElement('order');
      Writer.Attribute('number', '42');
      Writer.ElementText('customer', 'Maria & Sons');
      for I := Low(Skus) to High(Skus) do
      begin
        Writer.StartElement('item');
        Writer.Attribute('sku', StringRAL(Skus[I]));
        Writer.Text(StringRAL(Prices[I]));
        Writer.EndElement;
      end;
      Writer.EndElement;
      Writer.Flush;
    finally
      Writer.Free;
    end;
    SetLength(Result, Stream.Size);
    Move(Stream.Memory^, Pointer(Result)^, Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure ReadItems(const AXML: StringRAL);
var
  Reader: TRALXMLReader;
begin
  Reader := TRALXMLReader.Create;
  try
    // 2. pull: Read moves to the next token; nothing but the current one is kept
    Reader.SetInputString(AXML);
    while Reader.Read do
      if (Reader.Token = xtkStartElement) and (Reader.LocalName = 'item') then
        WriteLn('  item ', string(Reader.AttributeValue('sku')), ' costs ',
          string(Reader.ReadElementText));
  finally
    Reader.Free;
  end;
end;

procedure QueryOrder(const AXML: StringRAL);
var
  Doc: TRALXMLDocument;
  Nodes: TRALXMLNodeList;
begin
  Doc := TRALXMLDocument.Create;
  try
    // 3. DOM: load once, ask by path (a subset of XPath)
    Doc.LoadFromString(AXML);
    WriteLn('  customer: ', string(Doc.GetText('/order/customer')));
    WriteLn('  second item: ', string(Doc.GetText('order/item[2]')));
    WriteLn('  sku C3 costs: ', string(Doc.GetText('//item[@sku="C3"]')));
    WriteLn('  order number: ', string(Doc.GetAttribute('/order/@number')));
    Nodes := Doc.GetNodes('//item');
    try
      WriteLn('  items: ', Nodes.Count, ', first costs ', Nodes[0].AsFloat:0:2);
    finally
      Nodes.Free;
    end;
  finally
    Doc.Free;
  end;
end;

var
  XML: StringRAL;
begin
  XML := WriteOrder;
  WriteLn('Written:');
  WriteLn(string(XML));
  WriteLn('Pulled:');
  ReadItems(XML);
  WriteLn('Asked by path:');
  QueryOrder(XML);
end.
