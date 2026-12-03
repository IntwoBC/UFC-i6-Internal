controladdin "UFC ZATCA Dashboard"
{
    HorizontalStretch = true;
    VerticalStretch = true;
    MinimumHeight = 430;
    MinimumWidth = 720;
    RequestedHeight = 560;
    RequestedWidth = 1200;
    StartupScript = './resources/js/UFCZATCADashboard.js';

    event AddInReady();
    event OpenZatcaSetup();
    event OpenZatcaEntries();

    procedure RenderDashboard();
}
