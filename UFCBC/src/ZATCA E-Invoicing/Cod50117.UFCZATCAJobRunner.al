codeunit 50117 "UFC ZATCA Job Runner"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        Setup: Record "UFC ZATCA Setup";
        ApiMgt: Codeunit "UFC ZATCA API Mgt";
        ResultMessage: Text;
    begin
        if not Setup.Get('SETUP') then
            exit;
        if not Setup.Enabled then
            exit;
        if not Setup."Automatic Response Polling" then
            exit;

        // The API queue is FIFO. Poll one response per job execution so each
        // response is retained before it is acknowledged and removed upstream.
        ApiMgt.PollNextResponse(ResultMessage);
    end;
}
