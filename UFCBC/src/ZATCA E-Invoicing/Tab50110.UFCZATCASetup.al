table 50110 "UFC ZATCA Setup"
{
    Caption = 'UFC ZATCA Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled';
            DataClassification = SystemMetadata;
            InitValue = true;
        }
        field(11; Environment; Enum "UFC ZATCA Environment")
        {
            Caption = 'Environment';
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                SetEnvironmentEndpoints();
            end;
        }
        field(12; "API Base URL"; Text[2048])
        {
            Caption = 'API Base URL';
            DataClassification = SystemMetadata;
            ExtendedDatatype = URL;
        }
        field(13; "Token Endpoint"; Text[2048])
        {
            Caption = 'Token Endpoint';
            DataClassification = SystemMetadata;
            ExtendedDatatype = URL;
        }
        field(14; "Authentication Type"; Enum "UFC ZATCA Auth Type")
        {
            Caption = 'Authentication Type';
            DataClassification = SystemMetadata;
        }
        field(16; "Client ID"; Text[100])
        {
            Caption = 'Client ID / User';
            DataClassification = CustomerContent;
        }
        field(18; "API Version"; Code[20])
        {
            Caption = 'API Version';
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                "API Version" := LowerCase("API Version");
            end;
        }
        field(20; "Automatic Response Polling"; Boolean)
        {
            Caption = 'Automatic Response Polling';
            DataClassification = SystemMetadata;
        }
        field(21; "Secret Configured"; Boolean)
        {
            Caption = 'Authentication Secret Configured';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(22; "Last Test At"; DateTime)
        {
            Caption = 'Last Test At';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(23; "Last Test Message"; Text[250])
        {
            Caption = 'Last Test Message';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(24; "Seller Building No."; Text[20])
        {
            Caption = 'Seller Building No.';
            DataClassification = CustomerContent;
        }
        field(25; "Seller District"; Text[100])
        {
            Caption = 'Seller District';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if "Primary Key" = '' then
            "Primary Key" := 'SETUP';
        if "API Version" = '' then
            "API Version" := 'v1';
        "Authentication Type" := Enum::"UFC ZATCA Auth Type"::ClientCredentials;
        SetEnvironmentEndpoints();
    end;

    local procedure SetEnvironmentEndpoints()
    begin
        case Environment of
            Enum::"UFC ZATCA Environment"::UAT:
                begin
                    "API Base URL" := 'https://api-edi-uat.cfdev1.i6e.cloud';
                    "Token Endpoint" := 'https://api-edi-uat.cfdev1.i6e.cloud/oauth2/token';
                end;
            Enum::"UFC ZATCA Environment"::Production:
                begin
                    "API Base URL" := 'https://api-edi.infinite-paperless.com';
                    "Token Endpoint" := 'https://api-edi.infinite-paperless.com/oauth2/token';
                end;
        end;
    end;
}
