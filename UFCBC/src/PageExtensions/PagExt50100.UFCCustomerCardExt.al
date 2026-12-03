pageextension 50100 "UFC Customer Card Ext" extends "Customer Card"
{
    layout
    {
        addlast(General)
        {
            group("UFC i6 Customer Integration")
            {
                Caption = 'UFC i6 Customer Integration';

                field("UFC Airline Customer"; Rec."I2I Airline Customer")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this customer is included in the i6 customer master API.';
                }
                field("UFC Airline Code"; Rec."I2I Airline Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the airline IATA or ICAO code sent to i6.';
                }
            }
        }
    }
}
