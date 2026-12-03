controladdin "UFC SI Operations Dashboard"
{
    HorizontalStretch = true;
    VerticalStretch = true;
    // Use the normal Business Central workspace height and width, rather than
    // a compact dialog-sized dashboard.
    MinimumHeight = 780;
    MinimumWidth = 850;
    RequestedHeight = 900;
    RequestedWidth = 1400;
    // The dashboard styling is installed by the startup script. This avoids a
    // stylesheet-resource resolution issue in the hosted control add-in.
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
