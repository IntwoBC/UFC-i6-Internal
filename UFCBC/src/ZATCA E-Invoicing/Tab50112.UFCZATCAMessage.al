table 50112 "UFC ZATCA Message"
{
    Caption = 'UFC ZATCA Validation Message';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC ZATCA Messages";
    LookupPageId = "UFC ZATCA Messages";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = SystemMetadata;
            TableRelation = "UFC ZATCA Entry"."Entry No.";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = SystemMetadata;
        }
        field(10; Severity; Enum "UFC ZATCA Severity")
        {
            Caption = 'Severity';
            DataClassification = SystemMetadata;
        }
        field(11; Code; Code[50])
        {
            Caption = 'Code';
            DataClassification = CustomerContent;
        }
        field(12; Category; Text[100])
        {
            Caption = 'Category';
            DataClassification = CustomerContent;
        }
        field(13; Message; Text[2048])
        {
            Caption = 'Message';
            DataClassification = CustomerContent;
        }
        field(14; "Message Status"; Text[30])
        {
            Caption = 'Message Status';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.")
        {
            Clustered = true;
        }
        key(Severity; Severity)
        {
        }
    }
}
