codeunit 50111 "UFC i6 PO Inbound Service"
{
    [ServiceEnabled]
    procedure ReceivePurchaseOrder(payload: Text): Text
    begin
        exit(ImportMgt.ReceivePurchaseOrder(payload));
    end;

    var
        ImportMgt: Codeunit "UFC PO Import Mgt";
}
