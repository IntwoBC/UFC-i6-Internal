pageextension 50103 "UFC G/L Account Card Ext" extends "G/L Account Card"
{
    layout
    {
        addafter(Name)
        {
            field("Name in Arabic"; Rec."Name in Arabic")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the G/L account name in Arabic.';
            }
        }
    }
}
