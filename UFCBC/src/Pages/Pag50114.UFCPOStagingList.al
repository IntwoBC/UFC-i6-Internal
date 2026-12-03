page 50114 "UFC PO Staging List"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Staging';
    PageType = List;
    SourceTable = "UFC PO Header Staging";
    UsageCategory = None;
    CardPageId = "UFC PO Staging Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(StagingQueue)
            {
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
                field("Integration Status"; Rec."I2I Integration Status")
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
                field("Error Message"; Rec."I2I Error Message")
                {
                    ApplicationArea = All;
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
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessSelected)
            {
                ApplicationArea = All;
                Caption = 'Process Selected';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Creates and receives only the selected Open purchase order staging entries. Use Select More to select multiple entries. This action does not post purchase invoices.';

                trigger OnAction()
                var
                    SelectedHeaderStaging: Record "UFC PO Header Staging";
                    ProcessedCount: Integer;
                begin
                    CurrPage.SetSelectionFilter(SelectedHeaderStaging);
                    SelectedHeaderStaging.SetRange("I2I Integration Status", Enum::"UFC PO Integration Status"::Open);
                    if SelectedHeaderStaging.IsEmpty() then
                        Error(NoOpenSelectionErr);

                    ProcessedCount := ProcessingMgt.ProcessSelectedEntries(SelectedHeaderStaging);
                    CurrPage.Update(false);
                    Message(SelectedProcessedMsg, ProcessedCount);
                end;
            }
            action(ProcessAllOpen)
            {
                ApplicationArea = All;
                Caption = 'Process All Open';
                Image = Process;
                ToolTip = 'Creates and receives every Open purchase order staging entry currently shown by the page filter. This action does not post purchase invoices.';

                trigger OnAction()
                begin
                    ProcessingMgt.ProcessOpenEntries();
                    CurrPage.Update(false);
                end;
            }
            action(ResetForReprocessing)
            {
                ApplicationArea = All;
                Caption = 'Reset for Reprocessing';
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Resets a failed or interrupted Processing entry to Open. This does not delete or undo an existing Purchase Order or receipt.';

                trigger OnAction()
                begin
                    if not Confirm('Reset this staging entry to Open for reprocessing? Any linked Purchase Order or receipt will not be changed.') then
                        exit;

                    ProcessingMgt.ResetEntryForReprocessing(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(OpenLines)
            {
                ApplicationArea = All;
                Caption = 'Open Lines';
                Image = Lines;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LineStaging: Record "UFC PO Line Staging";
                begin
                    LineStaging.SetRange("I2I Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC PO Staging Lines", LineStaging);
                end;
            }
            action(ReviewErrors)
            {
                ApplicationArea = All;
                Caption = 'Review Errors';
                Image = ErrorLog;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ErrorLog: Record "UFC PO Error Log";
                begin
                    ErrorLog.SetRange("I2I Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC PO Error Log", ErrorLog);
                end;
            }
            action(ViewProcessingTimeline)
            {
                ApplicationArea = All;
                Caption = 'Processing Timeline';
                Image = History;
                Promoted = true;
                PromotedCategory = Process;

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
    end;

    var
        ProcessingMgt: Codeunit "UFC PO Processing Mgt";
        StatusStyle: Text;
        NoOpenSelectionErr: Label 'Select at least one Open purchase order staging entry, then choose Process Selected.';
        SelectedProcessedMsg: Label '%1 selected purchase order staging entries were processed. Review their status and Error Log for any failures.';
}
