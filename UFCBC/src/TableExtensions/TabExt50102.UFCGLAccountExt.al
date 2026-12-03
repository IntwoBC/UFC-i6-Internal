tableextension 50102 "UFC G/L Account Ext" extends "G/L Account"
{
    fields
    {
        field(50102; "Name in Arabic"; Text[200])
        {
            Caption = 'Name in Arabic';
            DataClassification = CustomerContent;
        }
    }
}
