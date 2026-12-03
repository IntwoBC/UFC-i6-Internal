pageextension 50104 "UFC Chart of Accounts Ext" extends "Chart of Accounts"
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
