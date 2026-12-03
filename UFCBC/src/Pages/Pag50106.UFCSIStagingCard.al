page 50106 "UFC SI Staging Card"
{
    ApplicationArea = All;
    Caption = 'Sales Invoice Staging';
    PageType = Card;
    SourceTable = "UFC SI Header Staging";
    Editable = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."I2I Entry No.")
                {
                    ApplicationArea = All;
                }
                field("I6 Invoice ID"; Rec."I2I I6 Invoice ID")
                {
                    ApplicationArea = All;
                }
                field("Customer No."; Rec."I2I Customer No.")
                {
                    ApplicationArea = All;
                }
                field("Shipment Date"; Rec."I2I Shipment Date")
                {
                    ApplicationArea = All;
                }
                field("External Document No."; Rec."I2I External Document No.")
                {
                    ApplicationArea = All;
                }
                field("Location Code"; Rec."I2I Location Code")
                {
                    ApplicationArea = All;
                }
            }
            group(Processing)
            {
                Caption = 'Processing';

                field("Integration Status"; Rec."I2I Integration Status")
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
                field("Error Message"; Rec."I2I Error Message")
                {
                    ApplicationArea = All;
                    MultiLine = true;
                    StyleExpr = ErrorMessageStyle;
                }
                field("Target Invoice No."; Rec."I2I Target Invoice No.")
                {
                    ApplicationArea = All;
                }
                field("Received At"; Rec."I2I Received At")
                {
                    ApplicationArea = All;
                }
                field("Processed At"; Rec."I2I Processed At")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "UFC SI Staging Lines")
            {
                ApplicationArea = All;
                Caption = 'Lines';
                SubPageLink = "I2I Header Entry No." = field("I2I Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ViewProcessingTimeline)
            {
                ApplicationArea = All;
                Caption = 'Processing Timeline';
                Image = History;
                ToolTip = 'View the processing steps recorded for this sales invoice staging entry.';

                trigger OnAction()
                var
                    ProcessingLog: Record "UFC SI Processing Log";
                begin
                    ProcessingLog.SetRange("I2I Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC SI Processing Timeline", ProcessingLog);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetStatusStyle();
    end;

    local procedure SetStatusStyle()
    begin
        StatusStyle := 'Standard';
        case Rec."I2I Integration Status" of
            Enum::"UFC SI Integration Status"::Open:
                StatusStyle := 'StandardAccent';
            Enum::"UFC SI Integration Status"::Processing:
                StatusStyle := 'Attention';
            Enum::"UFC SI Integration Status"::Success:
                StatusStyle := 'Favorable';
            Enum::"UFC SI Integration Status"::Failed:
                StatusStyle := 'Unfavorable';
        end;

        if Rec."I2I Error Message" <> '' then
            ErrorMessageStyle := 'Unfavorable'
        else
            ErrorMessageStyle := 'Standard';
    end;

    var
        StatusStyle: Text;
        ErrorMessageStyle: Text;
}
