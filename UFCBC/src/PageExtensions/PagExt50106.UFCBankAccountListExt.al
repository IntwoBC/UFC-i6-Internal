pageextension 50106 "UFC Bank Account List Ext" extends "Bank Account List"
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
