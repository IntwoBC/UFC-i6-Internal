codeunit 50119 "UFC PO Timeline Mgt"
{
    procedure LogStep(HeaderStaging: Record "UFC PO Header Staging"; Step: Text; Outcome: Enum "UFC PO Timeline Outcome"; Details: Text)
    var
        ProcessingLog: Record "UFC PO Processing Log";
    begin
        ProcessingLog.Init();
        ProcessingLog."Created At" := CurrentDateTime();
        ProcessingLog."Header Entry No." := HeaderStaging."I2I Entry No.";
        ProcessingLog."i6 Order Number" := HeaderStaging."I2I I6 Order Number";
        ProcessingLog.Step := CopyStr(Step, 1, MaxStrLen(ProcessingLog.Step));
        ProcessingLog.Outcome := Outcome;
        ProcessingLog.Details := CopyStr(Details, 1, MaxStrLen(ProcessingLog.Details));
        ProcessingLog.Insert(true);
        Commit();
    end;
}
