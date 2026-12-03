page 50119 "UFC ZATCA Entries"
{
    ApplicationArea = All;
    Caption = 'ZATCA E-Invoice Entries';
    PageType = List;
    SourceTable = "UFC ZATCA Entry";
    UsageCategory = None;
    CardPageId = "UFC ZATCA Entry Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Source Document Type"; Rec."Source Document Type")
                {
                    ApplicationArea = All;
                }
                field("Source Document No."; Rec."Source Document No.")
                {
                    ApplicationArea = All;
                }
                field("Invoice Number"; Rec."Invoice Number")
                {
                    ApplicationArea = All;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                }
                field("Invoice Category"; Rec."Invoice Category")
                {
                    ApplicationArea = All;
                }
                field("Document Amount"; Rec."Document Amount")
                {
                    ApplicationArea = All;
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                }
                field("ZATCA Status"; Rec."ZATCA Status")
                {
                    ApplicationArea = All;
                }
                field("Validation Warning Count"; Rec."Validation Warning Count")
                {
                    ApplicationArea = All;
                    Style = Attention;
                }
                field("Validation Error Count"; Rec."Validation Error Count")
                {
                    ApplicationArea = All;
                    Style = Unfavorable;
                }
                field("Submitted At"; Rec."Submitted At")
                {
                    ApplicationArea = All;
                }
                field("Response Received At"; Rec."Response Received At")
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
            action(UploadJsonPayload)
            {
                ApplicationArea = All;
                Caption = 'Upload JSON Payload';
                Image = Import;
                Promoted = true;
                PromotedCategory = New;
                ToolTip = 'Uploads an Infinite JSON invoice payload, validates the core documented requirements, and creates a ZATCA entry.';

                trigger OnAction()
                var
                    FileName: Text;
                    PayloadInStream: InStream;
                    PayloadBigText: BigText;
                    PayloadText: Text;
                    NewEntry: Record "UFC ZATCA Entry";
                begin
                    if not UploadIntoStream('Upload ZATCA JSON payload', '', 'JSON files (*.json)|*.json', FileName, PayloadInStream) then
                        exit;
                    PayloadBigText.Read(PayloadInStream);
                    PayloadBigText.GetSubText(PayloadText, 1);
                    PayloadMgt.CreateEntryFromJson(PayloadText, NewEntry);
                    CurrPage.Update(false);
                    Page.Run(Page::"UFC ZATCA Entry Card", NewEntry);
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
        case Rec.Status of
            Enum::"UFC ZATCA Entry Status"::ReadyToSubmit:
                StatusStyle := 'StandardAccent';
            Enum::"UFC ZATCA Entry Status"::Submitting,
            Enum::"UFC ZATCA Entry Status"::AwaitingResponse:
                StatusStyle := 'Attention';
            Enum::"UFC ZATCA Entry Status"::Cleared,
            Enum::"UFC ZATCA Entry Status"::Reported:
                StatusStyle := 'Favorable';
            Enum::"UFC ZATCA Entry Status"::Rejected,
            Enum::"UFC ZATCA Entry Status"::Failed:
                StatusStyle := 'Unfavorable';
        end;
    end;

    var
        PayloadMgt: Codeunit "UFC ZATCA Payload Mgt";
        StatusStyle: Text;
}
