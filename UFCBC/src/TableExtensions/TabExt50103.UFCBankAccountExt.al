tableextension 50103 "UFC Bank Account Ext" extends "Bank Account"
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
