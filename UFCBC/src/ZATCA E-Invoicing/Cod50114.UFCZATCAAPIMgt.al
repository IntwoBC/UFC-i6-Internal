codeunit 50114 "UFC ZATCA API Mgt"
{
    SingleInstance = true;

    procedure TestAuthentication(var ResultMessage: Text): Boolean
    var
        Setup: Record "UFC ZATCA Setup";
        AccessToken: Text;
        ErrorText: Text;
    begin
        Clear(ResultMessage);
        if GetAccessToken(AccessToken, ErrorText) then begin
            Setup.Get('SETUP');
            Setup."Last Test At" := CurrentDateTime();
            Setup."Last Test Message" := 'Authentication token acquired successfully.';
            Setup.Modify(true);
            ResultMessage := Setup."Last Test Message";
            exit(true);
        end;

        if Setup.Get('SETUP') then begin
            Setup."Last Test At" := CurrentDateTime();
            Setup."Last Test Message" := CopyStr(ErrorText, 1, MaxStrLen(Setup."Last Test Message"));
            Setup.Modify(true);
        end;
        ResultMessage := ErrorText;
        exit(false);
    end;

    procedure SubmitReadyEntries()
    var
        ZatcaEntry: Record "UFC ZATCA Entry";
    begin
        ZatcaEntry.SetRange(Status, Enum::"UFC ZATCA Entry Status"::ReadyToSubmit);
        if ZatcaEntry.FindSet(true) then
            repeat
                SubmitEntry(ZatcaEntry);
            until ZatcaEntry.Next() = 0;
    end;

    procedure SubmitEntry(var ZatcaEntry: Record "UFC ZATCA Entry"): Boolean
    var
        Setup: Record "UFC ZATCA Setup";
        Client: HttpClient;
        RequestContent: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        PayloadText: Text;
        ResponseText: Text;
        AccessToken: Text;
        ErrorText: Text;
    begin
        if ZatcaEntry.Status = Enum::"UFC ZATCA Entry Status"::Failed then
            if not PrepareFailedEntryForRetry(ZatcaEntry) then
                exit(false);

        if ZatcaEntry.Status <> Enum::"UFC ZATCA Entry Status"::ReadyToSubmit then
            exit(true);

        if not Setup.Get('SETUP') then begin
            SetEntryFailed(ZatcaEntry, 'ZATCA setup has not been created.');
            exit(false);
        end;
        if not Setup.Enabled then begin
            SetEntryFailed(ZatcaEntry, 'ZATCA integration is disabled in setup.');
            exit(false);
        end;

        ZatcaEntry.GetRequestPayload(PayloadText);
        if PayloadText = '' then begin
            SetEntryFailed(ZatcaEntry, 'The e-invoice entry does not contain a JSON request payload.');
            exit(false);
        end;

        if not GetAccessToken(AccessToken, ErrorText) then begin
            SetEntryFailed(ZatcaEntry, ErrorText);
            exit(false);
        end;

        if ZatcaEntry."Client Transmission ID" = '' then begin
            ZatcaEntry."Client Transmission ID" := NewCorrelationId();
            ZatcaEntry."Correlation ID" := ZatcaEntry."Client Transmission ID";
        end;
        ZatcaEntry."Channel ID" := '';
        ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Submitting;
        ZatcaEntry."Error Message" := '';
        ZatcaEntry.Modify(true);

        ConfigureAuthenticatedClient(Client, Setup, AccessToken, ZatcaEntry."Client Transmission ID");
        RequestContent.WriteFrom(PayloadText);
        RequestContent.GetHeaders(ContentHeaders);
        ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        if not Client.Post(JoinUrl(Setup."API Base URL", '/api/base/documents'), RequestContent, Response) then begin
            SetEntryFailed(ZatcaEntry, 'Business Central could not send the document to the ZATCA integration API.');
            exit(false);
        end;

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then begin
            ZatcaEntry.SetResponsePayload(ResponseText);
            SetEntryFailed(ZatcaEntry, GetHttpErrorText(Response, ResponseText));
            exit(false);
        end;

        ApplySubmissionResponse(ZatcaEntry, ResponseText);
        ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::AwaitingResponse;
        ZatcaEntry."Submitted At" := CurrentDateTime();
        ZatcaEntry.Modify(true);
        exit(true);
    end;

    procedure RetryFailedEntry(var ZatcaEntry: Record "UFC ZATCA Entry"): Boolean
    begin
        if not PrepareFailedEntryForRetry(ZatcaEntry) then
            exit(false);
        exit(SubmitEntry(ZatcaEntry));
    end;

    procedure CanRetryFailedEntry(ZatcaEntry: Record "UFC ZATCA Entry"): Boolean
    begin
        exit(
            (ZatcaEntry.Status = Enum::"UFC ZATCA Entry Status"::Failed) and
            (ZatcaEntry."Submitted At" = 0DT) and
            (ZatcaEntry."Transmission ID" = ''));
    end;

    procedure PollNextResponse(var ResultMessage: Text): Boolean
    var
        Setup: Record "UFC ZATCA Setup";
        ZatcaEntry: Record "UFC ZATCA Entry";
        Client: HttpClient;
        Response: HttpResponseMessage;
        AccessToken: Text;
        ErrorText: Text;
        ResponseText: Text;
        CorrelationId: Text;
        EventId: Text;
        QueueLengthText: Text;
        QueueLength: Integer;
    begin
        Clear(ResultMessage);
        if not Setup.Get('SETUP') then begin
            ResultMessage := 'ZATCA setup has not been created.';
            exit(false);
        end;
        if not Setup.Enabled then begin
            ResultMessage := 'ZATCA integration is disabled in setup.';
            exit(false);
        end;
        if not GetAccessToken(AccessToken, ErrorText) then begin
            ResultMessage := ErrorText;
            exit(false);
        end;

        ConfigureAuthenticatedClient(Client, Setup, AccessToken, '');
        if not Client.Get(JoinUrl(Setup."API Base URL", '/api/base/events-queue/statuses'), Response) then begin
            ResultMessage := 'Business Central could not retrieve a response from the ZATCA queue.';
            exit(false);
        end;

        if Response.HttpStatusCode() = 204 then begin
            ResultMessage := 'No ZATCA response is currently available in the queue.';
            exit(true);
        end;

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then begin
            ResultMessage := GetHttpErrorText(Response, ResponseText);
            exit(false);
        end;

        GetResponseHeader(Response, 'X-Edi-Correlationid', CorrelationId);
        GetResponseHeader(Response, 'X-Edi-Eventid', EventId);
        GetResponseHeader(Response, 'X-Edi-Queuelength', QueueLengthText);
        if CorrelationId = '' then begin
            ResultMessage := 'The queue response does not contain X-Edi-Correlationid. It was not acknowledged.';
            exit(false);
        end;

        ZatcaEntry.SetRange("Correlation ID", CorrelationId);
        if not ZatcaEntry.FindFirst() then begin
            ResultMessage := StrSubstNo('No UFC ZATCA entry matches correlation ID %1. The queue response was not acknowledged.', CorrelationId);
            exit(false);
        end;

        if not Evaluate(QueueLength, QueueLengthText) then
            QueueLength := 0;
        ApplyQueueResponse(ZatcaEntry, ResponseText, EventId, QueueLength);

        if EventId <> '' then begin
            if AcknowledgeResponse(ZatcaEntry, ResultMessage) then begin
                ResultMessage := StrSubstNo('Response received and acknowledged for invoice %1.', ZatcaEntry."Invoice Number");
                exit(true);
            end;
            exit(false);
        end;

        ResultMessage := StrSubstNo('Response received for invoice %1, but no event ID was returned for acknowledgement.', ZatcaEntry."Invoice Number");
        exit(true);
    end;

    procedure AcknowledgeResponse(var ZatcaEntry: Record "UFC ZATCA Entry"; var ResultMessage: Text): Boolean
    var
        Setup: Record "UFC ZATCA Setup";
        Client: HttpClient;
        Response: HttpResponseMessage;
        AccessToken: Text;
        ErrorText: Text;
        ResponseText: Text;
    begin
        Clear(ResultMessage);
        if ZatcaEntry."Response Acknowledged At" <> 0DT then
            exit(true);
        if ZatcaEntry."Event ID" = '' then begin
            ResultMessage := 'This entry does not have a queue event ID to acknowledge.';
            exit(false);
        end;
        if not Setup.Get('SETUP') then begin
            ResultMessage := 'ZATCA setup has not been created.';
            exit(false);
        end;
        if not GetAccessToken(AccessToken, ErrorText) then begin
            ResultMessage := ErrorText;
            exit(false);
        end;

        ConfigureAuthenticatedClient(Client, Setup, AccessToken, '');
        if not Client.Delete(JoinUrl(Setup."API Base URL", '/api/base/events-queue/statuses/' + ZatcaEntry."Event ID"), Response) then begin
            ResultMessage := 'Business Central could not acknowledge the ZATCA queue response.';
            exit(false);
        end;

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then begin
            ResultMessage := GetHttpErrorText(Response, ResponseText);
            exit(false);
        end;

        ZatcaEntry."Response Acknowledged At" := CurrentDateTime();
        ZatcaEntry.Modify(true);
        exit(true);
    end;

    local procedure GetAccessToken(var AccessToken: Text; var ErrorText: Text): Boolean
    var
        Setup: Record "UFC ZATCA Setup";
        Client: HttpClient;
        RequestContent: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        ResponseText: Text;
        AuthenticationSecret: Text;
        RequestBody: Text;
        TokenObject: JsonObject;
        JsonToken: JsonToken;
        ExpiresIn: Integer;
        Base64Convert: Codeunit "Base64 Convert";
    begin
        Clear(AccessToken);
        Clear(ErrorText);
        if (CachedAccessToken <> '') and (CurrentDateTime() < AccessTokenExpiresAt) then begin
            AccessToken := CachedAccessToken;
            exit(true);
        end;

        if not Setup.Get('SETUP') then begin
            ErrorText := 'ZATCA setup has not been created.';
            exit(false);
        end;
        if Setup."Token Endpoint" = '' then begin
            ErrorText := 'Token Endpoint is required in ZATCA Setup.';
            exit(false);
        end;
        if not SecretMgt.GetAuthenticationSecret(AuthenticationSecret) then begin
            ErrorText := 'The ZATCA authentication secret is not configured.';
            exit(false);
        end;

        if Setup."Authentication Type" <> Enum::"UFC ZATCA Auth Type"::ClientCredentials then begin
            ErrorText := 'OAuth client credentials (Basic) must be selected in ZATCA Setup.';
            exit(false);
        end;
        if Setup."Client ID" = '' then begin
            ErrorText := 'Client ID / User is required for OAuth client credentials authentication.';
            exit(false);
        end;
        RequestBody := 'grant_type=client_credentials';

        RequestContent.WriteFrom(RequestBody);
        RequestContent.GetHeaders(ContentHeaders);
        ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/x-www-form-urlencoded');
        Client.DefaultRequestHeaders.Add('Accept', 'application/json');
        Client.DefaultRequestHeaders.Add('Authorization', 'Basic ' + Base64Convert.ToBase64(Setup."Client ID" + ':' + AuthenticationSecret));
        if not Client.Post(Setup."Token Endpoint", RequestContent, Response) then begin
            ErrorText := 'Business Central could not call the OAuth token endpoint.';
            exit(false);
        end;

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then begin
            ErrorText := GetHttpErrorText(Response, ResponseText);
            exit(false);
        end;
        if not TokenObject.ReadFrom(ResponseText) then begin
            ErrorText := 'The OAuth token response is not valid JSON.';
            exit(false);
        end;
        if not TokenObject.Get('access_token', JsonToken) then begin
            ErrorText := 'The OAuth token response does not contain access_token.';
            exit(false);
        end;

        CachedAccessToken := JsonToken.AsValue().AsText();
        if CachedAccessToken = '' then begin
            ErrorText := 'The OAuth token response contains an empty access_token.';
            exit(false);
        end;
        ExpiresIn := 300;
        if TokenObject.Get('expires_in', JsonToken) then
            if JsonToken.IsValue() then
                ExpiresIn := JsonToken.AsValue().AsInteger();
        if ExpiresIn > 60 then
            AccessTokenExpiresAt := CurrentDateTime() + ((ExpiresIn - 60) * 1000)
        else
            AccessTokenExpiresAt := CurrentDateTime() + 30000;
        AccessToken := CachedAccessToken;
        exit(true);
    end;

    local procedure ConfigureAuthenticatedClient(var Client: HttpClient; Setup: Record "UFC ZATCA Setup"; AccessToken: Text; ClientTransmissionId: Text)
    begin
        Client.DefaultRequestHeaders.Add('Accept', 'application/json');
        Client.DefaultRequestHeaders.Add('Authorization', 'Bearer ' + AccessToken);
        if Setup."API Version" <> '' then
            Client.DefaultRequestHeaders.Add('X-EDI-Version', LowerCase(Setup."API Version"));
        if ClientTransmissionId <> '' then
            Client.DefaultRequestHeaders.Add('X-EDI-ClientTransmissionId', ClientTransmissionId);
    end;

    local procedure ApplySubmissionResponse(var ZatcaEntry: Record "UFC ZATCA Entry"; ResponseText: Text)
    var
        ResponseObject: JsonObject;
        TransmissionId: Text;
    begin
        if not ResponseObject.ReadFrom(ResponseText) then
            exit;

        if GetJsonText(ResponseObject, 'transmissionId', TransmissionId) then
            ZatcaEntry."Transmission ID" := CopyStr(TransmissionId, 1, MaxStrLen(ZatcaEntry."Transmission ID"));
        if (ZatcaEntry."Transmission ID" = '') and GetJsonText(ResponseObject, 'id', TransmissionId) then
            ZatcaEntry."Transmission ID" := CopyStr(TransmissionId, 1, MaxStrLen(ZatcaEntry."Transmission ID"));
    end;

    local procedure ApplyQueueResponse(var ZatcaEntry: Record "UFC ZATCA Entry"; ResponseText: Text; EventId: Text; QueueLength: Integer)
    var
        ResponseObject: JsonObject;
        ValidationObject: JsonObject;
        JsonToken: JsonToken;
        ReportingStatus: Text;
        ValidationStatus: Text;
        InvoiceNumber: Text;
        ExternalIdentifier: Text;
        QrCode: Text;
        SignedXml: Text;
        InvoiceHash: Text;
        CryptographicStamp: Text;
        WarningCount: Integer;
        ErrorCount: Integer;
        FirstError: Text;
    begin
        ZatcaEntry.SetResponsePayload(ResponseText);
        ZatcaEntry."Response Received At" := CurrentDateTime();
        ZatcaEntry."Event ID" := CopyStr(EventId, 1, MaxStrLen(ZatcaEntry."Event ID"));
        ZatcaEntry."Queue Length" := QueueLength;

        if not ResponseObject.ReadFrom(ResponseText) then begin
            SetEntryFailed(ZatcaEntry, 'The ZATCA queue response is not valid JSON. The raw response was retained.');
            exit;
        end;

        GetJsonText(ResponseObject, 'reportingStatus', ReportingStatus);
        GetJsonText(ResponseObject, 'invoiceNumber', InvoiceNumber);
        GetJsonText(ResponseObject, 'uniqueInvoiceIdentifier', ExternalIdentifier);
        GetJsonText(ResponseObject, 'qrCode', QrCode);
        GetJsonText(ResponseObject, 'signedXml', SignedXml);
        GetJsonText(ResponseObject, 'invoiceHash', InvoiceHash);
        GetJsonText(ResponseObject, 'cryptographicStamp', CryptographicStamp);
        if ReportingStatus <> '' then
            ZatcaEntry."ZATCA Status" := CopyStr(UpperCase(ReportingStatus), 1, MaxStrLen(ZatcaEntry."ZATCA Status"));
        if InvoiceNumber <> '' then
            ZatcaEntry."Invoice Number" := CopyStr(InvoiceNumber, 1, MaxStrLen(ZatcaEntry."Invoice Number"));
        ZatcaEntry."External Invoice Identifier" := CopyStr(ExternalIdentifier, 1, MaxStrLen(ZatcaEntry."External Invoice Identifier"));
        ZatcaEntry."Invoice Hash" := CopyStr(InvoiceHash, 1, MaxStrLen(ZatcaEntry."Invoice Hash"));
        ZatcaEntry."Cryptographic Stamp" := CopyStr(CryptographicStamp, 1, MaxStrLen(ZatcaEntry."Cryptographic Stamp"));
        if QrCode <> '' then
            ZatcaEntry.SetQrPayload(QrCode);
        if SignedXml <> '' then
            ZatcaEntry.SetSignedXml(SignedXml);

        DeleteMessages(ZatcaEntry."Entry No.");
        if ResponseObject.Get('validationResults', JsonToken) then
            if JsonToken.IsObject() then begin
                ValidationObject := JsonToken.AsObject();
                GetJsonText(ValidationObject, 'status', ValidationStatus);
                AddValidationMessages(ZatcaEntry."Entry No.", ValidationObject, 'infoMessages', Enum::"UFC ZATCA Severity"::Information, WarningCount, ErrorCount, FirstError);
                AddValidationMessages(ZatcaEntry."Entry No.", ValidationObject, 'warningMessages', Enum::"UFC ZATCA Severity"::Warning, WarningCount, ErrorCount, FirstError);
                AddValidationMessages(ZatcaEntry."Entry No.", ValidationObject, 'errorMessages', Enum::"UFC ZATCA Severity"::Error, WarningCount, ErrorCount, FirstError);
            end;

        ZatcaEntry."Validation Status" := CopyStr(UpperCase(ValidationStatus), 1, MaxStrLen(ZatcaEntry."Validation Status"));
        ZatcaEntry."Validation Warning Count" := WarningCount;
        ZatcaEntry."Validation Error Count" := ErrorCount;
        ZatcaEntry."Error Message" := '';

        if ErrorCount > 0 then begin
            ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Rejected;
            ZatcaEntry."Error Message" := CopyStr(FirstError, 1, MaxStrLen(ZatcaEntry."Error Message"));
        end else
            case UpperCase(ReportingStatus) of
                'CLEARED':
                    ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Cleared;
                'REPORTED':
                    ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Reported;
                else begin
                    ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Failed;
                    ZatcaEntry."Error Message" := CopyStr('The ZATCA response did not contain a recognised clearance or reporting status.', 1, MaxStrLen(ZatcaEntry."Error Message"));
                end;
            end;
        ZatcaEntry.Modify(true);
    end;

    local procedure AddValidationMessages(EntryNo: Integer; ValidationObject: JsonObject; ArrayName: Text; Severity: Enum "UFC ZATCA Severity"; var WarningCount: Integer; var ErrorCount: Integer; var FirstError: Text)
    var
        MessageArray: JsonArray;
        MessageObject: JsonObject;
        JsonToken: JsonToken;
        Index: Integer;
        MessageCode: Text;
        Category: Text;
        MessageText: Text;
        MessageStatus: Text;
    begin
        if not ValidationObject.Get(ArrayName, JsonToken) then
            exit;
        if not JsonToken.IsArray() then
            exit;
        MessageArray := JsonToken.AsArray();
        for Index := 0 to MessageArray.Count() - 1 do begin
            MessageArray.Get(Index, JsonToken);
            if not JsonToken.IsObject() then
                continue;
            MessageObject := JsonToken.AsObject();
            GetJsonText(MessageObject, 'code', MessageCode);
            GetJsonText(MessageObject, 'category', Category);
            GetJsonText(MessageObject, 'message', MessageText);
            GetJsonText(MessageObject, 'status', MessageStatus);
            AddMessage(EntryNo, Severity, MessageCode, Category, MessageText, MessageStatus);
            case Severity of
                Enum::"UFC ZATCA Severity"::Warning:
                    WarningCount += 1;
                Enum::"UFC ZATCA Severity"::Error:
                    begin
                        ErrorCount += 1;
                        if FirstError = '' then
                            FirstError := MessageText;
                    end;
            end;
        end;
    end;

    local procedure AddMessage(EntryNo: Integer; Severity: Enum "UFC ZATCA Severity"; MessageCode: Text; Category: Text; MessageText: Text; MessageStatus: Text)
    var
        ZatcaMessage: Record "UFC ZATCA Message";
        NextLineNo: Integer;
    begin
        ZatcaMessage.SetRange("Entry No.", EntryNo);
        if ZatcaMessage.FindLast() then
            NextLineNo := ZatcaMessage."Line No." + 10000
        else
            NextLineNo := 10000;
        ZatcaMessage.Init();
        ZatcaMessage."Entry No." := EntryNo;
        ZatcaMessage."Line No." := NextLineNo;
        ZatcaMessage.Severity := Severity;
        ZatcaMessage.Code := CopyStr(MessageCode, 1, MaxStrLen(ZatcaMessage.Code));
        ZatcaMessage.Category := CopyStr(Category, 1, MaxStrLen(ZatcaMessage.Category));
        ZatcaMessage.Message := CopyStr(MessageText, 1, MaxStrLen(ZatcaMessage.Message));
        ZatcaMessage."Message Status" := CopyStr(MessageStatus, 1, MaxStrLen(ZatcaMessage."Message Status"));
        ZatcaMessage.Insert(true);
    end;

    local procedure DeleteMessages(EntryNo: Integer)
    var
        ZatcaMessage: Record "UFC ZATCA Message";
    begin
        ZatcaMessage.SetRange("Entry No.", EntryNo);
        ZatcaMessage.DeleteAll(true);
    end;

    local procedure GetJsonText(SourceObject: JsonObject; PropertyName: Text; var Value: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(Value);
        if not SourceObject.Get(PropertyName, JsonToken) then
            exit(false);
        if not JsonToken.IsValue() then
            exit(false);
        Value := JsonToken.AsValue().AsText();
        exit(true);
    end;

    local procedure GetResponseHeader(Response: HttpResponseMessage; HeaderName: Text; var HeaderValue: Text)
    var
        ResponseHeaders: HttpHeaders;
        HeaderValues: List of [Text];
    begin
        Clear(HeaderValue);
        ResponseHeaders := Response.Headers();
        if not ResponseHeaders.GetValues(HeaderName, HeaderValues) then
            exit;
        HeaderValues.Get(1, HeaderValue);
    end;

    local procedure SetEntryFailed(var ZatcaEntry: Record "UFC ZATCA Entry"; ErrorText: Text)
    begin
        ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Failed;
        ZatcaEntry."Error Message" := CopyStr(ErrorText, 1, MaxStrLen(ZatcaEntry."Error Message"));
        ZatcaEntry.Modify(true);
    end;

    local procedure PrepareFailedEntryForRetry(var ZatcaEntry: Record "UFC ZATCA Entry"): Boolean
    begin
        if not CanRetryFailedEntry(ZatcaEntry) then
            exit(false);

        Clear(ZatcaEntry."Response Payload");
        ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::ReadyToSubmit;
        ZatcaEntry."Error Message" := '';
        ZatcaEntry."Validation Status" := '';
        ZatcaEntry."Validation Warning Count" := 0;
        ZatcaEntry."Validation Error Count" := 0;
        ZatcaEntry."Response Received At" := 0DT;
        DeleteMessages(ZatcaEntry."Entry No.");
        ZatcaEntry.Modify(true);
        exit(true);
    end;

    local procedure GetHttpErrorText(Response: HttpResponseMessage; ResponseText: Text): Text
    begin
        if ResponseText = '' then
            exit(StrSubstNo('HTTP %1 returned by the ZATCA integration API.', Response.HttpStatusCode()));
        exit(StrSubstNo('HTTP %1: %2', Response.HttpStatusCode(), CopyStr(ResponseText, 1, 1800)));
    end;

    local procedure JoinUrl(BaseUrl: Text; Path: Text): Text
    begin
        if BaseUrl = '' then
            exit(Path);
        if CopyStr(BaseUrl, StrLen(BaseUrl), 1) = '/' then
            BaseUrl := CopyStr(BaseUrl, 1, StrLen(BaseUrl) - 1);
        exit(BaseUrl + Path);
    end;

    local procedure NewCorrelationId(): Text
    begin
        exit(DelChr(Format(CreateGuid()), '=', '{}'));
    end;

    var
        SecretMgt: Codeunit "UFC ZATCA Secret Mgt";
        CachedAccessToken: Text;
        AccessTokenExpiresAt: DateTime;
}
