table 50107 "UFC PO Header Staging"
{
    Caption = 'UFC i6 Purchase Order Header Staging';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC PO Staging List";
    LookupPageId = "UFC PO Staging List";

    fields
    {
        field(1; "I2I Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "I2I I6 Order Number"; Code[20])
        {
            Caption = 'i6 Order Number';
            DataClassification = CustomerContent;
        }
        field(11; "I2I Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
            DataClassification = CustomerContent;
            TableRelation = Vendor;
        }
        field(12; "I2I Document Date"; Date)
        {
            Caption = 'Document Date';
            DataClassification = CustomerContent;
        }
        field(13; "I2I Integration Status"; Enum "UFC PO Integration Status")
        {
            Caption = 'Integration Status';
            DataClassification = SystemMetadata;
        }
        field(14; "I2I Error Message"; Text[2048])
        {
            Caption = 'Error Message';
            DataClassification = CustomerContent;
        }
        field(15; "I2I Received At"; DateTime)
        {
            Caption = 'Received At';
            DataClassification = SystemMetadata;
        }
        field(16; "I2I Processed At"; DateTime)
        {
            Caption = 'Processed At';
            DataClassification = SystemMetadata;
        }
        field(17; "I2I Source System"; Code[20])
        {
            Caption = 'Source System';
            DataClassification = SystemMetadata;
        }
        field(18; "I2I Correlation ID"; Text[100])
        {
            Caption = 'Correlation ID';
            DataClassification = SystemMetadata;
        }
        field(19; "I2I Target Purchase Order No."; Code[20])
        {
            Caption = 'Target Purchase Order No.';
            DataClassification = CustomerContent;
            TableRelation = "Purchase Header"."No." where("Document Type" = const(Order));
        }
    }

    keys
    {
        key(PK; "I2I Entry No.")
        {
            Clustered = true;
        }
        key(Order; "I2I I6 Order Number")
        {
        }
        key(Status; "I2I Integration Status", "I2I Received At")
        {
        }
        key(Received; "I2I Received At")
        {
        }
    }
}
