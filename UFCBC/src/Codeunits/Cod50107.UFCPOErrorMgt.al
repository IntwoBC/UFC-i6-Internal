codeunit 50107 "UFC PO Error Mgt"
{
    procedure LogError(ErrorStage: Enum "UFC PO Error Stage"; OrderNo: Code[20]; HeaderEntryNo: Integer; CorrelationId: Text; ErrorText: Text)
    var
        ErrorLog: Record "UFC PO Error Log";
    begin
        ErrorLog.Init();
        ErrorLog."I2I Created At" := CurrentDateTime();
        ErrorLog."I2I Error Stage" := ErrorStage;
        ErrorLog."I2I I6 Order Number" := OrderNo;
        ErrorLog."I2I Header Entry No." := HeaderEntryNo;
        ErrorLog."I2I Correlation ID" := CopyStr(CorrelationId, 1, MaxStrLen(ErrorLog."I2I Correlation ID"));
        ErrorLog."I2I Message" := CopyStr(ErrorText, 1, MaxStrLen(ErrorLog."I2I Message"));
        ErrorLog.Insert(true);
    end;
}
