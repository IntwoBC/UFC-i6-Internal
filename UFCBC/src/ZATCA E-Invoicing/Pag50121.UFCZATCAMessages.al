page 50121 "UFC ZATCA Messages"
{
    ApplicationArea = All;
    Caption = 'ZATCA Validation Messages';
    PageType = ListPart;
    SourceTable = "UFC ZATCA Message";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Messages)
            {
                field(Severity; Rec.Severity)
                {
                    ApplicationArea = All;
                    StyleExpr = SeverityStyle;
                }
                field(Code; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(Category; Rec.Category)
                {
                    ApplicationArea = All;
                }
                field(Message; Rec.Message)
                {
                    ApplicationArea = All;
                }
                field("Message Status"; Rec."Message Status")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        case Rec.Severity of
            Enum::"UFC ZATCA Severity"::Information:
                SeverityStyle := 'StandardAccent';
            Enum::"UFC ZATCA Severity"::Warning:
                SeverityStyle := 'Attention';
            Enum::"UFC ZATCA Severity"::Error:
                SeverityStyle := 'Unfavorable';
        end;
    end;

    var
        SeverityStyle: Text;
}
