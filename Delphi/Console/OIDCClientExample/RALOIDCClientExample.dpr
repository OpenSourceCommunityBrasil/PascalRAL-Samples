program RALOIDCClientExample;

{$APPTYPE CONSOLE}
{$IFDEF FPC}
  {$MODE DELPHI}{$H+}
{$ENDIF}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Classes, SysUtils,
  RALTypes, RALClient,
  {$IFDEF FPC}RALfpHTTPClient{$ELSE}RALIndyClient{$ENDIF},
  RALOIDC;

// OpenID Connect login of a console program (device flow, RFC 8628): the
// program shows a code, the user types it on another device, and the program
// gets the tokens and learns who logged in. It needs an OpenID provider
// (Keycloak, Auth0, Okta...), from the environment:
//   RAL_OIDC_ISSUER     e.g. https://sso.example.com/realms/shop
//   RAL_OIDC_CLIENT_ID  a client of the provider with the device flow on
//   RAL_OIDC_CLIENT_SECRET  only for a confidential client

function Env(const AName, ADefault: string): string;
begin
  Result := GetEnvironmentVariable(AName);
  if Result = '' then
    Result := ADefault;
end;

var
  Client: TRALClient;
  Auth: TRALClientOIDCAuth;
  Device: TRALOIDCDeviceCode;
  Error: StringRAL;
begin
  if (Env('RAL_OIDC_ISSUER', '') = '') or (Env('RAL_OIDC_CLIENT_ID', '') = '') then
  begin
    WriteLn('Nothing to do: set RAL_OIDC_ISSUER and RAL_OIDC_CLIENT_ID',
      ' (and RAL_OIDC_CLIENT_SECRET for a confidential client).');
    Exit;
  end;

  Client := TRALClient.Create(nil);
  Auth := TRALClientOIDCAuth.Create(Client);
  try
    // 1. The issuer gives every endpoint through its discovery document
    Auth.Issuer := StringRAL(Env('RAL_OIDC_ISSUER', ''));
    Auth.ClientID := StringRAL(Env('RAL_OIDC_CLIENT_ID', ''));
    Auth.ClientSecret := StringRAL(Env('RAL_OIDC_CLIENT_SECRET', ''));

    // 2. The provider hands out a code for the user
    try
      if not Auth.StartDeviceFlow(Device, Error) then
      begin
        WriteLn('The provider refused the device flow: ', Error);
        Exit;
      end;
    except
      on E: Exception do
      begin
        WriteLn('The provider did not answer: ', E.Message);
        Exit;
      end;
    end;
    WriteLn('Open ', Device.VerificationURI, ' and type the code ', Device.UserCode);
    Flush(Output);

    // 3. Wait for the user to approve (up to 5 minutes)
    if not Auth.WaitDeviceFlow(Device, 300, Error) then
    begin
      WriteLn('No login: ', Error);
      Exit;
    end;

    // 4. The id_token says who logged in; the client keeps the tokens and renews them
    WriteLn('Logged in as ', Auth.IdClaims.GetClaim('preferred_username'),
      ' (sub ', Auth.IdClaims.GetClaim('sub'), ')');
    Client.Authentication := Auth;
  finally
    Auth.Free;
    Client.Free;
  end;
end.
