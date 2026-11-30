program RALMCPDBToolsExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  {$IFDEF FPC}
  RALfpHTTPServer, RALDBSQLDB,
  {$ELSE}
  RALIndyServer,
  // FireDAC, linked statically for SQLite
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.Stan.Def,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.ConsoleUI.Wait, RALDBFireDAC,
  {$ENDIF}
  RALTypes, RALServer, RALDBBase, RALDBModule, RALMCPServer, RALMCPModule, RALMCPDBTools;

// MCP tools whose body is one fixed SQL statement: the model only fills the
// parameters, it never writes SQL. The basics of a server are in ConsoleApplication.

procedure RunSQL(ADB: TRALDBModule; const ASQL: StringRAL);
var
  vDB: TRALDBBase;
  vRows, vLast: Int64RAL;
begin
  vDB := ADB.AcquireDatabase(nil, nil);
  try
    vRows := 0;
    vLast := 0;
    vDB.ExecSQL(ASQL, nil, vRows, vLast);
  finally
    ADB.ReleaseDatabase(vDB);
  end;
end;

var
  Server: TRALServer;
  DB: TRALDBModule;
  MCP: TRALMCPServer;
  MCPModule: TRALMCPModule;
  DBTools: TRALMCPDBTools;
  Tool: TRALMCPDBTool;
  DBFile: string;
  IsNew: Boolean;
begin
  DBFile := ExtractFilePath(ParamStr(0)) + 'orders.db';
  IsNew := not FileExists(DBFile);
  Server := {$IFDEF FPC}TRALfpHttpServer{$ELSE}TRALIndyServer{$ENDIF}.Create(nil);
  DB := TRALDBModule.Create(nil);
  MCP := TRALMCPServer.Create(nil);
  MCPModule := TRALMCPModule.Create(nil);
  DBTools := TRALMCPDBTools.Create(nil);
  try
    // the database (the same module the DBWare uses)
    {$IFDEF FPC}
    DB.DatabaseLink := 'SQLDB';
    {$IFDEF LINUX}
    DB.LibLocation := '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0';
    {$ENDIF}
    {$ELSE}
    DB.DatabaseLink := 'FireDAC';
    {$ENDIF}
    DB.DatabaseType := dtSQLite;
    DB.Database := StringRAL(DBFile);
    if IsNew then
    begin
      RunSQL(DB, 'create table orders (id integer primary key, customer varchar(40), ' +
        'status varchar(10), total numeric(10,2))');
      RunSQL(DB, 'insert into orders (customer, status, total) values ' +
        '(''Ana'', ''open'', 120.00), (''Bruno'', ''open'', 75.50), (''Carla'', ''shipped'', 310.00)');
    end;

    // the MCP server, served at /mcp
    MCP.ServerName := 'MCPDBToolsExample';
    MCPModule.MCPServer := MCP;
    MCPModule.Server := Server;

    // 1. the bridge: the tools run on a connection of DBModule
    DBTools.DBModule := DB;
    DBTools.MCPServer := MCP;

    // 2. a query tool: each :name of the SQL is a parameter of the tool
    Tool := DBTools.Tools.AddTool('orders_by_status', 'Lists the orders with a status',
      'select id, customer, total from orders where status = :status');
    Tool.Params.AddParam('status', mptString, 'open or shipped');

    // 3. a statement tool: ReadOnly False answers the rows it changed
    Tool := DBTools.Tools.AddTool('ship_order', 'Marks an order as shipped',
      'update orders set status = ''shipped'' where id = :id');
    Tool.ReadOnly := False;
    Tool.Params.AddParam('id', mptInteger, 'the order number');
    DBTools.Publish;

    Server.Port := 8000;
    Server.Active := True;
    WriteLn('MCP on http://127.0.0.1:8000/mcp  (database orders.db)');
    WriteLn('Press ENTER to finish');
    ReadLn;
    Server.Active := False;
  finally
    DBTools.Free;
    MCPModule.Free;
    MCP.Free;
    DB.Free;
    Server.Free;
  end;
end.
