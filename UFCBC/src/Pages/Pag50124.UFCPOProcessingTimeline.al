page 50124 "UFC PO Processing Timeline"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Processing Timeline';
    PageType = List;
    SourceTable = "UFC PO Processing Log";
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Timeline)
            {
                field("Created At"; Rec."Created At")
                {
                    ApplicationArea = All;
                }
                field(Step; Rec.Step)
                {
                    ApplicationArea = All;
                }
                field(Outcome; Rec.Outcome)
                {
                    ApplicationArea = All;
                    StyleExpr = OutcomeStyle;
                }
                field(Details; Rec.Details)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        case Rec.Outcome of
            Enum::"UFC PO Timeline Outcome"::Success:
                OutcomeStyle := 'Favorable';
            Enum::"UFC PO Timeline Outcome"::Error:
                OutcomeStyle := 'Unfavorable';
            else
                OutcomeStyle := 'Attention';
        end;
    end;

    var
        OutcomeStyle: Text;
}
