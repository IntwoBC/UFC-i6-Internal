codeunit 50113 "UFC ZATCA Secret Mgt"
{
    procedure SetAuthenticationSecret(AuthenticationSecret: Text)
    begin
        if AuthenticationSecret = '' then
            exit;

        IsolatedStorage.SetEncrypted(AuthenticationSecretKeyLbl, AuthenticationSecret, DataScope::Company);
    end;

    procedure GetAuthenticationSecret(var AuthenticationSecret: Text): Boolean
    begin
        Clear(AuthenticationSecret);
        exit(IsolatedStorage.Get(AuthenticationSecretKeyLbl, DataScope::Company, AuthenticationSecret));
    end;

    procedure HasAuthenticationSecret(): Boolean
    begin
        exit(IsolatedStorage.Contains(AuthenticationSecretKeyLbl, DataScope::Company));
    end;

    procedure DeleteAuthenticationSecret()
    begin
        if HasAuthenticationSecret() then
            IsolatedStorage.Delete(AuthenticationSecretKeyLbl, DataScope::Company);
    end;

    var
        AuthenticationSecretKeyLbl: Label 'UFCZATCAAuthenticationSecret', Locked = true;
}
