enum 50106 "UFC ZATCA Auth Type"
{
    Extensible = false;

    value(0; Password)
    {
        Caption = 'OAuth password';
    }
    value(1; ClientCredentials)
    {
        Caption = 'OAuth client credentials (Basic)';
    }
}
