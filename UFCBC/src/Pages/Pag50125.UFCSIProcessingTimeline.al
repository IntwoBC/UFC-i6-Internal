page 50125 "UFC SI Processing Timeline"
{
    ApplicationArea = All;
    Caption = 'Sales Invoice Processing Timeline';
    PageType = List;
    SourceTable = "UFC SI Processing Log";
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Timeline)
            {
                field("Created At"; Rec."I2I Created At")
                {
                    ApplicationArea = All;
                }
                field(Step; Rec."I2I Step")
                {
                    ApplicationArea = All;
                }
                field(Outcome; Rec."I2I Outcome")
                {
                    ApplicationArea = All;
                    StyleExpr = OutcomeStyle;
                }
                field(Details; Rec."I2I Details")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        case Rec."I2I Outcome" of
            Enum::"UFC SI Timeline Outcome"::Success:
                OutcomeStyle := 'Favorable';
            Enum::"UFC SI Timeline Outcome"::Error:
                OutcomeStyle := 'Unfavorable';
            else
                OutcomeStyle := 'Attention';
        end;
    end;

    var
        OutcomeStyle: Text;
}
