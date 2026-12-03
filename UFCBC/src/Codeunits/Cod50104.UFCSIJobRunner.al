codeunit 50104 "UFC SI Job Runner"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ProcessingMgt.ProcessOpenEntries();
        PurchaseProcessingMgt.ProcessOpenEntries();
    end;

    var
        ProcessingMgt: Codeunit "UFC SI Processing Mgt";
        PurchaseProcessingMgt: Codeunit "UFC PO Processing Mgt";
}
