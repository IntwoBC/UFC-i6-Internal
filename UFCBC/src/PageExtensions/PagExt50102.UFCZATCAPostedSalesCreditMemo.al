pageextension 50102 "UFC ZATCA Posted Sales Cr Memo" extends "Posted Sales Credit Memo"
{
    actions
    {
        addlast(Processing)
        {
            action(CreateZatcaEntry)
            {
                ApplicationArea = All;
                Caption = 'Create ZATCA Credit Note Entry';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Creates a ZATCA JSON payload entry from this posted sales credit memo. Review the entry before submitting it.';

                trigger OnAction()
                var
                    ZatcaEntry: Record "UFC ZATCA Entry";
                begin
                    SourceMgt.CreateEntryFromPostedSalesCrMemo(Rec, ZatcaEntry);
                    Page.Run(Page::"UFC ZATCA Entry Card", ZatcaEntry);
                end;
            }
        }
    }

    var
        SourceMgt: Codeunit "UFC ZATCA Source Mgt";
}
