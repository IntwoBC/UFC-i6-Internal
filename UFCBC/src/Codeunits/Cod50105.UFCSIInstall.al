codeunit 50105 "UFC SI Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Setup: Record "UFC SI Integration Setup";
        ActivityCue: Record "UFC SI Activity Cue";
        ZatcaSetup: Record "UFC ZATCA Setup";
    begin
        if not Setup.Get() then begin
            Setup.Init();
            Setup.Insert(true);
        end;

        if not ActivityCue.Get() then begin
            ActivityCue.Init();
            ActivityCue.Insert(true);
        end;

        if not ZatcaSetup.Get('SETUP') then begin
            ZatcaSetup.Init();
            ZatcaSetup."Primary Key" := 'SETUP';
            ZatcaSetup.Insert(true);
        end;
    end;
}
