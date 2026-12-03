pageextension 50105 "UFC Bank Account Card Ext" extends "Bank Account Card"
{
    layout
    {
        addafter(Name)
        {
            field("Name in Arabic"; Rec."Name in Arabic")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the bank account name in Arabic.';
            }
        }
    }
}
