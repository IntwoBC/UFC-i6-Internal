pageextension 50101 "UFC ZATCA Posted Sales Invoice" extends "Posted Sales Invoice"
{
    actions
    {
        addlast(Processing)
        {
            action(CreateZatcaEntry)
            {
                ApplicationArea = All;
                Caption = 'Create ZATCA E-Invoice Entry';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Creates a ZATCA JSON payload entry from this posted sales invoice. Review the entry before submitting it.';

                trigger OnAction()
                var
                    ZatcaEntry: Record "UFC ZATCA Entry";
                begin
                    SourceMgt.CreateEntryFromPostedSalesInvoice(Rec, ZatcaEntry);
                    Page.Run(Page::"UFC ZATCA Entry Card", ZatcaEntry);
                end;
            }
        }
    }

    var
        SourceMgt: Codeunit "UFC ZATCA Source Mgt";
}
