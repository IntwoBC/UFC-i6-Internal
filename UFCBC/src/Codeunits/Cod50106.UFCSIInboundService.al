codeunit 50106 "UFC i6 SI Inbound Service"
{
    [ServiceEnabled]
    procedure ReceiveSalesInvoice(payload: Text): Text
    begin
        exit(ImportMgt.ReceiveSalesInvoice(payload));
    end;

    var
        ImportMgt: Codeunit "UFC SI Import Mgt";
}

