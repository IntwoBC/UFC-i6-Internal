page 50112 "UFC PO Staging Lines"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Staging Lines';
    PageType = ListPart;
    SourceTable = "UFC PO Line Staging";
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Lines)
            {
                field("I6 Line No."; Rec."I2I I6 Line No.")
                {
                    ApplicationArea = All;
                }
                field("Item No."; Rec."I2I Item No.")
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."I2I Location Code")
                {
                    ApplicationArea = All;
                }
                field(Quantity; Rec."I2I Quantity")
                {
                    ApplicationArea = All;
                }
                field("Unit of Measure Code"; Rec."I2I Unit of Measure Code")
                {
                    ApplicationArea = All;
                }
                field("Direct Unit Cost Excl. VAT"; Rec."I2I Direct Unit Cost Excl. VAT")
                {
                    ApplicationArea = All;
                }
                field("Integration Status"; Rec."I2I Integration Status")
                {
                    ApplicationArea = All;
                }
                field("Error Message"; Rec."I2I Error Message")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
