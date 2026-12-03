page 50105 "UFC SI Staging List"
{
    ApplicationArea = All;
    Caption = 'Sales Invoice Staging';
    PageType = List;
    SourceTable = "UFC SI Header Staging";
    UsageCategory = None;
    CardPageId = "UFC SI Staging Card";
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
                field("Integration Status"; Rec."I2I Integration Status")
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
                field("Error Message"; Rec."I2I Error Message")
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
        area(factboxes)
        {
            part(StagingDetails; "UFC SI Staging Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "I2I Entry No." = field("I2I Entry No.");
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
                ToolTip = 'Processes only the selected Open sales invoice staging entries. Use Select More to select multiple entries.';

                trigger OnAction()
                var
                    SelectedHeaderStaging: Record "UFC SI Header Staging";
                    ProcessedCount: Integer;
                begin
                    CurrPage.SetSelectionFilter(SelectedHeaderStaging);
                    SelectedHeaderStaging.SetRange("I2I Integration Status", Enum::"UFC SI Integration Status"::Open);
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
                ToolTip = 'Processes every Open sales invoice staging entry currently shown by the page filter.';

                trigger OnAction()
                begin
                    ProcessingMgt.ProcessOpenEntries();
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
                    LineStaging: Record "UFC SI Line Staging";
                begin
                    LineStaging.SetRange("I2I Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC SI Staging Lines", LineStaging);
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
                    ErrorLog: Record "UFC SI Error Log";
                begin
                    ErrorLog.SetRange("I2I Header Entry No.", Rec."I2I Entry No.");
                    Page.Run(Page::"UFC SI Error Log", ErrorLog);
                end;
            }
            action(ViewProcessingTimeline)
            {
                ApplicationArea = All;
                Caption = 'Processing Timeline';
                Image = History;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'View the processing steps recorded for the selected sales invoice staging entry.';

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
    end;

    var
        ProcessingMgt: Codeunit "UFC SI Processing Mgt";
        StatusStyle: Text;
        NoOpenSelectionErr: Label 'Select at least one Open sales invoice staging entry, then choose Process Selected.';
        SelectedProcessedMsg: Label '%1 selected sales invoice staging entries were processed. Review their status and Error Log for any failures.';
}
