table 50100 "UFC SI Integration Setup"
{
    Caption = 'UFC i6 Integration Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "I2I Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(10; "I2I Endpoint URL"; Text[2048])
        {
            Caption = 'Legacy i6 Endpoint URL';
            DataClassification = SystemMetadata;
            ExtendedDatatype = URL;
        }
        field(11; "I2I Request Query"; Text[2048])
        {
            Caption = 'Request Query';
            DataClassification = SystemMetadata;
        }
        field(12; "I2I Authorization Type"; Enum "UFC SI Authorization Type")
        {
            Caption = 'Legacy Outbound Authorization Type';
            DataClassification = SystemMetadata;
        }
        field(13; "I2I Authorization Reference"; Code[100])
        {
            Caption = 'Legacy Outbound Authorization Reference';
            DataClassification = SystemMetadata;
            ToolTip = 'Identifies the approved secure secret, certificate, or OAuth configuration. Do not store the actual credential in this setup table.';
        }
        field(14; "I2I API Version"; Code[20])
        {
            Caption = 'API Version';
            DataClassification = SystemMetadata;
        }
        field(15; "I2I SO Inbound Service Enabled"; Boolean)
        {
            Caption = 'SO Inbound Service Enabled';
            DataClassification = SystemMetadata;
            InitValue = true;
        }
        field(16; "I2I Default Source System"; Code[20])
        {
            Caption = 'Default Source System';
            DataClassification = SystemMetadata;
            InitValue = 'i6';
        }
        field(17; "I2I Last Pull At"; DateTime)
        {
            Caption = 'Last Sales Invoice i6 Receipt At';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(18; "I2I Last Pull Message"; Text[250])
        {
            Caption = 'Last Sales Invoice i6 Receipt Message';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(20; "I2I PO Inbound Service Enabled"; Boolean)
        {
            Caption = 'PO Inbound Service Enabled';
            DataClassification = SystemMetadata;
            InitValue = true;
        }
        field(21; "I2I Last PO Receipt At"; DateTime)
        {
            Caption = 'Last Purchase Order i6 Receipt At';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(22; "I2I Last PO Receipt Message"; Text[250])
        {
            Caption = 'Last Purchase Order i6 Receipt Message';
            DataClassification = SystemMetadata;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "I2I Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        if "I2I Default Source System" = '' then
            "I2I Default Source System" := 'i6';
    end;
}
