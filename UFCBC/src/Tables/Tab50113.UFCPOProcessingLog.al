table 50113 "UFC PO Processing Log"
{
    Caption = 'Purchase Order Processing Timeline';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC PO Processing Timeline";
    LookupPageId = "UFC PO Processing Timeline";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "Created At"; DateTime)
        {
            Caption = 'Created At';
            DataClassification = SystemMetadata;
        }
        field(11; "Header Entry No."; Integer)
        {
            Caption = 'Header Entry No.';
            DataClassification = SystemMetadata;
            TableRelation = "UFC PO Header Staging"."I2I Entry No.";
        }
        field(12; "i6 Order Number"; Code[20])
        {
            Caption = 'i6 Order Number';
            DataClassification = CustomerContent;
        }
        field(13; Step; Text[80])
        {
            Caption = 'Step';
            DataClassification = SystemMetadata;
        }
        field(14; Outcome; Enum "UFC PO Timeline Outcome")
        {
            Caption = 'Outcome';
            DataClassification = SystemMetadata;
        }
        field(15; Details; Text[2048])
        {
            Caption = 'Details';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(HeaderTimeline; "Header Entry No.", "Created At", "Entry No.")
        {
        }
    }
}
