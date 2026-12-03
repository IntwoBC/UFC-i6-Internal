table 50108 "UFC PO Line Staging"
{
    Caption = 'UFC i6 Purchase Order Line Staging';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC PO Staging Lines";
    LookupPageId = "UFC PO Staging Lines";

    fields
    {
        field(1; "I2I Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "I2I Header Entry No."; Integer)
        {
            Caption = 'Header Entry No.';
            DataClassification = SystemMetadata;
            TableRelation = "UFC PO Header Staging"."I2I Entry No.";
        }
        field(11; "I2I I6 Line No."; Integer)
        {
            Caption = 'i6 Line No.';
            DataClassification = CustomerContent;
        }
        field(12; "I2I Item No."; Code[20])
        {
            Caption = 'Item No.';
            DataClassification = CustomerContent;
            TableRelation = Item;
        }
        field(13; "I2I Location Code"; Code[10])
        {
            Caption = 'Location Code';
            DataClassification = CustomerContent;
            TableRelation = Location;
        }
        field(14; "I2I Quantity"; Decimal)
        {
            Caption = 'Quantity';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
        }
        field(15; "I2I Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
            DataClassification = CustomerContent;
            TableRelation = "Unit of Measure";
        }
        field(16; "I2I Direct Unit Cost Excl. VAT"; Decimal)
        {
            Caption = 'Direct Unit Cost Excl. VAT';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
        }
        field(17; "I2I Integration Status"; Enum "UFC PO Integration Status")
        {
            Caption = 'Integration Status';
            DataClassification = SystemMetadata;
        }
        field(18; "I2I Error Message"; Text[2048])
        {
            Caption = 'Error Message';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "I2I Entry No.")
        {
            Clustered = true;
        }
        key(HeaderLine; "I2I Header Entry No.", "I2I I6 Line No.")
        {
            Unique = true;
        }
    }
}
