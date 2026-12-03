table 50114 "UFC SI Processing Log"
{
    Caption = 'Sales Invoice Processing Timeline';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC SI Processing Timeline";
    LookupPageId = "UFC SI Processing Timeline";

    fields
    {
        field(1; "I2I Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "I2I Created At"; DateTime)
        {
            Caption = 'Created At';
            DataClassification = SystemMetadata;
        }
        field(11; "I2I Header Entry No."; Integer)
        {
            Caption = 'Header Entry No.';
            DataClassification = SystemMetadata;
            TableRelation = "UFC SI Header Staging"."I2I Entry No.";
        }
        field(12; "I2I I6 Invoice ID"; Code[20])
        {
            Caption = 'i6 Invoice ID';
            DataClassification = CustomerContent;
        }
        field(13; "I2I Step"; Text[80])
        {
            Caption = 'Step';
            DataClassification = SystemMetadata;
        }
        field(14; "I2I Outcome"; Enum "UFC SI Timeline Outcome")
        {
            Caption = 'Outcome';
            DataClassification = SystemMetadata;
        }
        field(15; "I2I Details"; Text[2048])
        {
            Caption = 'Details';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "I2I Entry No.")
        {
            Clustered = true;
        }
        key(HeaderTimeline; "I2I Header Entry No.", "I2I Created At", "I2I Entry No.")
        {
        }
    }
}
