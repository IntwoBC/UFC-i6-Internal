codeunit 50120 "UFC SI Timeline Mgt"
{
    procedure LogStep(HeaderStaging: Record "UFC SI Header Staging"; Step: Text; Outcome: Enum "UFC SI Timeline Outcome"; Details: Text)
    var
        ProcessingLog: Record "UFC SI Processing Log";
    begin
        ProcessingLog.Init();
        ProcessingLog."I2I Created At" := CurrentDateTime();
        ProcessingLog."I2I Header Entry No." := HeaderStaging."I2I Entry No.";
        ProcessingLog."I2I I6 Invoice ID" := HeaderStaging."I2I I6 Invoice ID";
        ProcessingLog."I2I Step" := CopyStr(Step, 1, MaxStrLen(ProcessingLog."I2I Step"));
        ProcessingLog."I2I Outcome" := Outcome;
        ProcessingLog."I2I Details" := CopyStr(Details, 1, MaxStrLen(ProcessingLog."I2I Details"));
        ProcessingLog.Insert(true);
        Commit();
    end;
}
