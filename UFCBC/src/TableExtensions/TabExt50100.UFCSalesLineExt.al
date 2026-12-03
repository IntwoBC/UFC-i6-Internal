tableextension 50100 "UFC Sales Line Ext" extends "Sales Line"
{
    fields
    {
        field(50100; "I2I Ticket No.-"; Text[100])
        {
            Caption = 'Ticket No.';
            DataClassification = CustomerContent;
        }
        field(50101; "I2I Destination"; Text[100])
        {
            Caption = 'Destination';
            DataClassification = CustomerContent;
        }
        field(50102; "I2I Sub Customer"; Text[100])
        {
            Caption = 'Sub Customer';
            DataClassification = CustomerContent;
        }
        field(50103; "I2I Aircraft Type"; Text[100])
        {
            Caption = 'Aircraft Type';
            DataClassification = CustomerContent;
        }
    }
}
