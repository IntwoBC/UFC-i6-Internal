page 50100 "UFC SI Integration Setup"
{
    ApplicationArea = All;
    Caption = 'UFC Integration Setup';
    PageType = Card;
    SourceTable = "UFC SI Integration Setup";
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(SalesInboundService)
            {
                Caption = 'Sales Inbound Service';

                field("SO Inbound Service Enabled"; Rec."I2I SO Inbound Service Enabled")
                {
                    ApplicationArea = All;
                    Caption = 'SO Inbound Service Enabled';
                    ToolTip = 'Specifies whether Business Central accepts inbound i6 sales payloads.';
                }
            }
            group(InboundSettings)
            {
                Caption = 'Inbound Processing';

                field("Default Source System"; Rec."I2I Default Source System")
                {
                    ApplicationArea = All;
                }
            }
            group(PurchaseInboundService)
            {
                Caption = 'Purchase Inbound Service';

                field("PO Inbound Service Enabled"; Rec."I2I PO Inbound Service Enabled")
                {
                    ApplicationArea = All;
                    Caption = 'PO Inbound Service Enabled';
                    ToolTip = 'Specifies whether Business Central accepts inbound i6 purchase-order payloads.';
                }
            }
            group(LastReceipt)
            {
                Caption = 'Last Sales Invoice i6 Receipt';

                field("Last Pull At"; Rec."I2I Last Pull At")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Last Pull Message"; Rec."I2I Last Pull Message")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
            group(LastPurchaseReceipt)
            {
                Caption = 'Last Purchase Order i6 Receipt';

                field("Last PO Receipt At"; Rec."I2I Last PO Receipt At")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Last PO Receipt Message"; Rec."I2I Last PO Receipt Message")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UploadI6Json)
            {
                ApplicationArea = All;
                Caption = 'Upload Test JSON';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Temporary test tool. Uploads an i6 sales invoice JSON file, validates mandatory values, and stages only valid data.';

                trigger OnAction()
                var
                    FileName: Text;
                    FileInStream: InStream;
                    PayloadText: Text;
                    PayloadBigText: BigText;
                begin
                    if not UploadIntoStream('Upload i6 Sales Invoice JSON', '', 'JSON files (*.json)|*.json', FileName, FileInStream) then
                        exit;

                    PayloadBigText.Read(FileInStream);
                    PayloadBigText.GetSubText(PayloadText, 1);
                    SalesInboundService.ReceiveSalesInvoice(PayloadText);
                    CurrPage.Update(false);
                end;
            }
            action(VATMapping)
            {
                ApplicationArea = All;
                Caption = 'VAT Mapping';
                Image = MapAccounts;
                RunObject = page "UFC SI VAT Mapping";
            }
            action(UploadPurchaseOrderJson)
            {
                ApplicationArea = All;
                Caption = 'Upload Test PO JSON';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Temporary test tool. Uploads an i6 purchase order JSON file, validates mandatory values, and stages only valid data.';

                trigger OnAction()
                var
                    FileName: Text;
                    FileInStream: InStream;
                    PayloadText: Text;
                    PayloadBigText: BigText;
                begin
                    if not UploadIntoStream('Upload i6 Purchase Order JSON', '', 'JSON files (*.json)|*.json', FileName, FileInStream) then
                        exit;

                    PayloadBigText.Read(FileInStream);
                    PayloadBigText.GetSubText(PayloadText, 1);
                    PurchaseInboundService.ReceivePurchaseOrder(PayloadText);
                    CurrPage.Update(false);
                end;
            }
            action(HydrantLocations)
            {
                ApplicationArea = All;
                Caption = 'Hydrant Locations';
                Image = Warehouse;
                RunObject = page "UFC SI Hydrant Locations";
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset;
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert;
        end;
    end;

    var
        SalesInboundService: Codeunit "UFC i6 SI Inbound Service";
        PurchaseInboundService: Codeunit "UFC i6 PO Inbound Service";
}
