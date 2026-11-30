program ralProtobufExample;
{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALProtobuf,
  Shop in 'Shop.pas';

// Protocol Buffers: Shop.pas was written by tools/ralprotoc from shop.proto:
//   ralprotoc -out=. shop.proto
// The program fills a message, writes it as bytes, reads it back, and shows the JSON.

var
  Order, Decoded: TOrder;
  Item: TItem;
  Bytes: TBytes;
  Hex: string;
  I: Integer;
begin
  Order := TOrder.Create;
  Decoded := TOrder.Create;
  try
    // 1. Fill the message: each .proto message is a class
    Order.Id := 1001;
    Order.Customer := 'Ana';
    Order.Status := STATUS_SHIPPED;
    Item := Order.Items.Add;
    Item.Product := 'Cafe';
    Item.Qty := 2;
    Item.Price := 12.5;

    // 2. Encode: the binary format of Protocol Buffers
    Bytes := Order.Encode;
    Hex := '';
    for I := 0 to High(Bytes) do
      Hex := Hex + IntToHex(Bytes[I], 2);
    WriteLn(Length(Bytes), ' bytes: ', Hex);

    // 3. Decode into another message
    Decoded.Decode(Bytes);
    WriteLn('decoded: ', Decoded.Customer, ' ordered ', Decoded.Items.Items[0].Qty, ' x ',
      Decoded.Items.Items[0].Product, ', status ', StatusToName(Decoded.Status));

    // 4. The same message as the canonical JSON of proto3
    WriteLn(Order.ToJSON);
  finally
    Decoded.Free;
    Order.Free;
  end;
end.
