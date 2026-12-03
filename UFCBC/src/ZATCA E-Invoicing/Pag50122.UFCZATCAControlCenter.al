page 50122 "UFC ZATCA Control Center"
{
    ApplicationArea = All;
    Caption = 'ZATCA Compliant E-Invoices';
    PageType = Card;
    UsageCategory = Tasks;

    layout
    {
        area(content)
        {
            usercontrol(ZatcaDashboard; "UFC ZATCA Dashboard")
            {
                ApplicationArea = All;

                trigger AddInReady()
                begin
                    CurrPage.ZatcaDashboard.RenderDashboard();
                end;

                trigger OpenZatcaSetup()
                begin
                    Page.Run(Page::"UFC ZATCA Setup");
                end;

                trigger OpenZatcaEntries()
                begin
                    Page.Run(Page::"UFC ZATCA Entries");
                end;
            }
        }
    }
}
