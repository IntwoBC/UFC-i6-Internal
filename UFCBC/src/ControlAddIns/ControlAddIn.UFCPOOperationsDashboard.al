controladdin "UFC PO Operations Dashboard"
{
    HorizontalStretch = true;
    VerticalStretch = true;
    MinimumHeight = 780;
    MinimumWidth = 850;
    RequestedHeight = 900;
    RequestedWidth = 1400;
    StartupScript = './resources/js/UFCSIOperationsDashboard.js';

    event AddInReady();
    event RefreshDashboard();
    event ProcessReady();
    event ProcessSelected(SelectedEntryNosJson: Text);
    event ResetFailed();
    event ReviewErrors();
    event OpenStaging();
    event OpenEntry(EntryNo: Integer);

    procedure RenderDashboard(DashboardJson: Text)
}
