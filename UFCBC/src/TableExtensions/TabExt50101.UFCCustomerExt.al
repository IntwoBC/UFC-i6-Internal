tableextension 50101 "UFC Customer Ext" extends Customer
{
    fields
    {
        field(50100; "I2I Airline Customer"; Boolean)
        {
            Caption = 'Airline Customer';
            DataClassification = CustomerContent;
        }
        field(50101; "I2I Airline Code"; Text[100])
        {
            Caption = 'Airline Code';
            DataClassification = CustomerContent;
        }
    }
}
