codeunit 50118 "UFC ZATCA Upgrade"
{
    Subtype = Upgrade;

    trigger OnUpgradePerCompany()
    var
        ZatcaEntry: Record "UFC ZATCA Entry";
        ZatcaSetup: Record "UFC ZATCA Setup";
        SourceMgt: Codeunit "UFC ZATCA Source Mgt";
    begin
        if ZatcaSetup.Get('SETUP') then begin
            if ZatcaSetup."Authentication Type" <> Enum::"UFC ZATCA Auth Type"::ClientCredentials then
                ZatcaSetup."Authentication Type" := Enum::"UFC ZATCA Auth Type"::ClientCredentials;
            if ZatcaSetup."API Version" = '' then
                ZatcaSetup."API Version" := 'v1'
            else
                ZatcaSetup."API Version" := LowerCase(ZatcaSetup."API Version");
            ZatcaSetup.Modify(true);
        end;

        ZatcaEntry.SetRange("Document Amount", 0);
        ZatcaEntry.SetFilter("Source Document Type", '%1|%2', 'Posted Sales Invoice', 'Posted Sales Credit Memo');
        if ZatcaEntry.FindSet(true) then
            repeat
                SourceMgt.RefreshEntryDocumentAmount(ZatcaEntry);
            until ZatcaEntry.Next() = 0;
    end;
}
