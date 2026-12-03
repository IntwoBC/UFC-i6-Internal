page 50123 "UFC ZATCA E-Invoice Entry"
{
    ApplicationArea = All;
    Caption = 'ZATCA E-Invoice Entry';
    PageType = Card;
    SourceTable = "UFC ZATCA Entry";
    Editable = false;

    layout
    {
        area(content)
        {
            usercontrol(ZatcaEntry; "UFC ZATCA Entry Response")
            {
                ApplicationArea = All;

                trigger AddInReady()
                begin
                    AddInIsReady := true;
                    LoadEntry();
                end;

                trigger RefreshResponse()
                begin
                    CurrPage.Update(false);
                    LoadEntry();
                end;

                trigger BackToEntries()
                begin
                    Page.Run(Page::"UFC ZATCA Entries");
                    CurrPage.Close();
                end;

                trigger DownloadSignedXml()
                begin
                    DownloadBlob(1);
                end;

                trigger DownloadQrPayload()
                begin
                    DownloadBlob(2);
                end;

                trigger DownloadRawResponse()
                begin
                    DownloadBlob(3);
                end;

                trigger OpenSourceDocument()
                begin
                    OpenSourceDocument();
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ViewEInvoiceResponse)
            {
                ApplicationArea = All;
                Caption = 'View E-Invoice Response';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Page.Run(Page::"UFC ZATCA Entry Card", Rec);
                end;
            }
            action(SubmitToZatca)
            {
                ApplicationArea = All;
                Caption = 'Submit to ZATCA';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    ApiMgt.SubmitEntry(Rec);
                    CurrPage.Update(false);
                    LoadEntry();
                end;
            }
            action(PollNextResponse)
            {
                ApplicationArea = All;
                Caption = 'Poll Next Response';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ResultMessage: Text;
                begin
                    if ApiMgt.PollNextResponse(ResultMessage) then
                        Message(ResultMessage)
                    else
                        Error(ResultMessage);
                    CurrPage.Update(false);
                    LoadEntry();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if AddInIsReady then
            LoadEntry();
    end;

    local procedure LoadEntry()
    var
        ZatcaMessage: Record "UFC ZATCA Message";
        Model: JsonObject;
        Messages: JsonArray;
        MessageObject: JsonObject;
        ResponseText: Text;
    begin
        if not AddInIsReady then
            exit;
        if Rec."Entry No." = 0 then
            exit;

        Rec.CalcFields("Signed XML", "QR Payload", "Response Payload");
        Model.Add('viewMode', 'entry');
        Model.Add('documentNo', Rec."Source Document No.");
        Model.Add('invoiceNo', Rec."Invoice Number");
        Model.Add('customer', Rec."Customer Name");
        Model.Add('amount', Format(Rec."Document Amount"));
        Model.Add('currency', Rec."Currency Code");
        Model.Add('status', Format(Rec.Status));
        Model.Add('validationStatus', Rec."Validation Status");
        Model.Add('warningCount', Rec."Validation Warning Count");
        Model.Add('errorCount', Rec."Validation Error Count");
        Model.Add('queuedAt', FormatDateTime(Rec."Queued At"));
        Model.Add('submittedAt', FormatDateTime(Rec."Submitted At"));
        Model.Add('responseReceivedAt', FormatDateTime(Rec."Response Received At"));
        Model.Add('transmissionId', Rec."Transmission ID");
        Model.Add('correlationId', Rec."Correlation ID");
        Model.Add('eventId', Rec."Event ID");
        Model.Add('channelId', Rec."Channel ID");
        Model.Add('invoiceHash', Rec."Invoice Hash");
        Model.Add('hasSignedXml', Rec."Signed XML".HasValue());
        Model.Add('hasQrPayload', Rec."QR Payload".HasValue());
        Model.Add('hasRawResponse', Rec."Response Payload".HasValue());
        Model.Add('canOpenSource', CanOpenSourceDocument());
        Model.Add('notice', GetNotice());

        ZatcaMessage.SetRange("Entry No.", Rec."Entry No.");
        if ZatcaMessage.FindSet() then
            repeat
                Clear(MessageObject);
                MessageObject.Add('severity', Format(ZatcaMessage.Severity));
                MessageObject.Add('code', ZatcaMessage.Code);
                MessageObject.Add('message', ZatcaMessage.Message);
                Messages.Add(MessageObject.Clone().AsObject());
            until ZatcaMessage.Next() = 0;
        Model.Add('messages', Messages);
        Model.WriteTo(ResponseText);
        CurrPage.ZatcaEntry.RenderResponse(ResponseText);
    end;

    local procedure GetNotice(): Text
    begin
        case Rec.Status of
            Enum::"UFC ZATCA Entry Status"::Cleared,
            Enum::"UFC ZATCA Entry Status"::Reported:
                if Rec."Validation Warning Count" > 0 then
                    exit('ZATCA has processed the invoice and returned a response. The invoice is accepted with warnings; review the details below.')
                else
                    exit('ZATCA has processed the invoice successfully and returned its evidence.');
            Enum::"UFC ZATCA Entry Status"::AwaitingResponse:
                exit('The invoice has been submitted and is awaiting the asynchronous ZATCA response.');
            Enum::"UFC ZATCA Entry Status"::Rejected:
                exit('ZATCA rejected this invoice. Review the validation errors before submitting a corrected document.');
        end;
        exit('Review the invoice entry and submit it to ZATCA when ready.');
    end;

    local procedure CanOpenSourceDocument(): Boolean
    begin
        exit((Rec."Source Document Type" = 'Posted Sales Invoice') or (Rec."Source Document Type" = 'Posted Sales Credit Memo'));
    end;

    local procedure OpenSourceDocument()
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
    begin
        case Rec."Source Document Type" of
            'Posted Sales Invoice':
                if SalesInvoiceHeader.Get(Rec."Source Document No.") then
                    Page.Run(Page::"Posted Sales Invoice", SalesInvoiceHeader);
            'Posted Sales Credit Memo':
                if SalesCrMemoHeader.Get(Rec."Source Document No.") then
                    Page.Run(Page::"Posted Sales Credit Memo", SalesCrMemoHeader);
            else
                Message('This entry was created from an uploaded JSON payload, so there is no linked Business Central source document.');
        end;
    end;

    local procedure DownloadBlob(PayloadType: Integer)
    var
        PayloadInStream: InStream;
        FileName: Text;
        FileFilter: Text;
        DialogTitle: Text;
    begin
        case PayloadType of
            1:
                begin
                    Rec.CalcFields("Signed XML");
                    if not Rec."Signed XML".HasValue() then
                        Error('No signed XML is available for this ZATCA entry.');
                    Rec."Signed XML".CreateInStream(PayloadInStream, TextEncoding::UTF8);
                    FileName := Rec."Invoice Number" + '-signed.xml';
                    FileFilter := 'XML files (*.xml)|*.xml';
                    DialogTitle := 'Download signed XML';
                end;
            2:
                begin
                    Rec.CalcFields("QR Payload");
                    if not Rec."QR Payload".HasValue() then
                        Error('No QR payload is available for this ZATCA entry.');
                    Rec."QR Payload".CreateInStream(PayloadInStream, TextEncoding::UTF8);
                    FileName := Rec."Invoice Number" + '-qr-payload.txt';
                    FileFilter := 'Text files (*.txt)|*.txt';
                    DialogTitle := 'Download QR payload';
                end;
            3:
                begin
                    Rec.CalcFields("Response Payload");
                    if not Rec."Response Payload".HasValue() then
                        Error('No response payload is available for this ZATCA entry.');
                    Rec."Response Payload".CreateInStream(PayloadInStream, TextEncoding::UTF8);
                    FileName := Rec."Invoice Number" + '-response.json';
                    FileFilter := 'JSON files (*.json)|*.json';
                    DialogTitle := 'Download raw response';
                end;
        end;
        DownloadFromStream(PayloadInStream, DialogTitle, '', FileFilter, FileName);
    end;

    local procedure FormatDateTime(Value: DateTime): Text
    begin
        if Value = 0DT then
            exit('');
        exit(Format(Value));
    end;

    var
        ApiMgt: Codeunit "UFC ZATCA API Mgt";
        AddInIsReady: Boolean;
}
