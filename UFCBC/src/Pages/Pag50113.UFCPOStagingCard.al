page 50113 "UFC PO Staging Card"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Staging';
    PageType = Card;
    SourceTable = "UFC PO Header Staging";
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
                field("I6 Order Number"; Rec."I2I I6 Order Number")
                {
                    ApplicationArea = All;
                }
                field("Vendor No."; Rec."I2I Vendor No.")
                {
                    ApplicationArea = All;
                }
                field("Document Date"; Rec."I2I Document Date")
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
                field("Target Purchase Order No."; Rec."I2I Target Purchase Order No.")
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
                field("Correlation ID"; Rec."I2I Correlation ID")
                {
                    ApplicationArea = All;
                }
            }
            part(Lines; "UFC PO Staging Lines")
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
            action(ResetForReprocessing)
            {
                ApplicationArea = All;
                Caption = 'Reset for Reprocessing';
                ToolTip = 'Resets a failed or interrupted Processing entry to Open. This does not delete or undo an existing Purchase Order or receipt.';

                trigger OnAction()
                var
                    ProcessingMgt: Codeunit "UFC PO Processing Mgt";
                begin
                    if not Confirm('Reset this staging entry to Open for reprocessing? Any linked Purchase Order or receipt will not be changed.') then
                        exit;

                    ProcessingMgt.ResetEntryForReprocessing(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ViewProcessingTimeline)
            {
                ApplicationArea = All;
                Caption = 'Processing Timeline';
                Image = History;

                trigger OnAction()
                var
                    ProcessingLog: Record "UFC PO Processing Log";
                begin
                    ProcessingLog.SetRange("Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC PO Processing Timeline", ProcessingLog);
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
            Enum::"UFC PO Integration Status"::Open:
                StatusStyle := 'StandardAccent';
            Enum::"UFC PO Integration Status"::Processing:
                StatusStyle := 'Attention';
            Enum::"UFC PO Integration Status"::Success:
                StatusStyle := 'Favorable';
            Enum::"UFC PO Integration Status"::Failed:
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
