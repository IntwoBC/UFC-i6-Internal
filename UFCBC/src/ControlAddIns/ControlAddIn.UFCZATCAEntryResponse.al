controladdin "UFC ZATCA Entry Response"
{
    HorizontalStretch = true;
    VerticalStretch = true;
    MinimumHeight = 900;
    MinimumWidth = 850;
    RequestedHeight = 1040;
    RequestedWidth = 1350;
    StartupScript = './resources/js/UFCZATCAEntryResponse.js';

    event AddInReady();
    event RefreshResponse();
    event BackToEntries();
    event DownloadSignedXml();
    event DownloadQrPayload();
    event DownloadRawResponse();
    event DownloadRequestPayload();
    event CopyInvoiceHash();
    event OpenSourceDocument();

    procedure RenderResponse(ResponseJson: Text)
}
