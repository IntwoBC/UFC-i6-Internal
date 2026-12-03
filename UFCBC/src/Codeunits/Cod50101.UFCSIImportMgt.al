codeunit 50101 "UFC SI Import Mgt"
{
    procedure ReceiveSalesInvoice(payload: Text): Text
    var
        Setup: Record "UFC SI Integration Setup";
        HeaderTemp: Record "UFC SI Header Staging" temporary;
        LineTemp: Record "UFC SI Line Staging" temporary;
        CorrelationId: Text;
        ErrorText: Text;
    begin
        EnsureSetup(Setup);
        CorrelationId := Format(CreateGuid());

        if not Setup."I2I SO Inbound Service Enabled" then
            LogInboundErrorAndFail(Setup, Enum::"UFC SI Error Stage"::Endpoint, '', CorrelationId, 'The UFC i6 sales inbound service is disabled.');
        if not BuildValidatedPayload(payload, Setup."I2I Default Source System", CorrelationId, HeaderTemp, LineTemp, ErrorText) then
            LogInboundErrorAndFail(Setup, Enum::"UFC SI Error Stage"::MandatoryValidation, HeaderTemp."I2I I6 Invoice ID", CorrelationId, ErrorText);

        if not CheckDuplicateInvoice(HeaderTemp."I2I I6 Invoice ID", ErrorText) then
            LogInboundErrorAndFail(Setup, Enum::"UFC SI Error Stage"::Staging, HeaderTemp."I2I I6 Invoice ID", CorrelationId, ErrorText);

        StoreValidatedPayload(HeaderTemp, LineTemp);
        UpdateReceiptResult(Setup, StrSubstNo('Received and staged i6 invoice %1.', HeaderTemp."I2I I6 Invoice ID"));
        exit(BuildSuccessResponse(HeaderTemp, CorrelationId));
    end;

    local procedure LogInboundErrorAndFail(var Setup: Record "UFC SI Integration Setup"; ErrorStage: Enum "UFC SI Error Stage"; InvoiceId: Code[20]; CorrelationId: Text; ErrorText: Text)
    begin
        ErrorMgt.LogError(ErrorStage, InvoiceId, 0, CorrelationId, ErrorText);
        UpdateReceiptResult(Setup, ErrorText);
        Commit();
        Error(ErrorText);
    end;

    local procedure BuildSuccessResponse(HeaderTemp: Record "UFC SI Header Staging" temporary; CorrelationId: Text): Text
    var
        ResponseJson: JsonObject;
        ResponseText: Text;
    begin
        ResponseJson.Add('status', 'Accepted');
        ResponseJson.Add('message', 'Mandatory validation passed and the invoice was stored in staging.');
        ResponseJson.Add('i6InvoiceId', HeaderTemp."I2I I6 Invoice ID");
        ResponseJson.Add('correlationId', CorrelationId);
        ResponseJson.Add('stagingStatus', 'Open');
        ResponseJson.WriteTo(ResponseText);
        exit(ResponseText);
    end;

    local procedure EnsureSetup(var Setup: Record "UFC SI Integration Setup")
    begin
        if Setup.Get() then
            exit;

        Setup.Init();
        Setup.Insert(true);
    end;


    local procedure UpdateReceiptResult(var Setup: Record "UFC SI Integration Setup"; Message: Text)
    begin
        Setup."I2I Last Pull At" := CurrentDateTime();
        Setup."I2I Last Pull Message" := CopyStr(Message, 1, MaxStrLen(Setup."I2I Last Pull Message"));
        Setup.Modify(true);
    end;

    local procedure BuildValidatedPayload(PayloadText: Text; SourceSystem: Code[20]; CorrelationId: Text; var HeaderTemp: Record "UFC SI Header Staging" temporary; var LineTemp: Record "UFC SI Line Staging" temporary; var ErrorText: Text): Boolean
    var
        RootJson: JsonObject;
        HeaderJson: JsonObject;
        LineJson: JsonObject;
        LinesJson: JsonArray;
        JsonToken: JsonToken;
        ShipmentDateText: Text;
        RequiredText: Text;
        RequiredQuantity: Decimal;
        LineNo: Integer;
        Index: Integer;
    begin
        Clear(ErrorText);
        HeaderTemp.DeleteAll();
        LineTemp.DeleteAll();

        if not ReadInboundJson(PayloadText, RootJson) then begin
            ErrorText := 'The i6 request payload is not valid JSON.';
            exit(false);
        end;

        if not RootJson.Get('header', JsonToken) then begin
            ErrorText := 'header is missing from the i6 request payload.';
            exit(false);
        end;
        HeaderJson := JsonToken.AsObject();

        HeaderTemp.Init();
        HeaderTemp."I2I Entry No." := 1;
        if not GetRequiredText(HeaderJson, 'orderNumber', RequiredText, ErrorText) then
            exit(false);
        HeaderTemp."I2I I6 Invoice ID" := CopyStr(RequiredText, 1, MaxStrLen(HeaderTemp."I2I I6 Invoice ID"));
        if not GetRequiredText(HeaderJson, 'customerNumber', RequiredText, ErrorText) then
            exit(false);
        HeaderTemp."I2I Customer No." := CopyStr(RequiredText, 1, MaxStrLen(HeaderTemp."I2I Customer No."));
        if not GetRequiredText(HeaderJson, 'orderDate', ShipmentDateText, ErrorText) then
            exit(false);
        if not Evaluate(HeaderTemp."I2I Shipment Date", ShipmentDateText) then begin
            ErrorText := 'header.orderDate is not a valid date.';
            exit(false);
        end;
        if not GetRequiredText(HeaderJson, 'externalDocumentNo', RequiredText, ErrorText) then
            exit(false);
        HeaderTemp."I2I External Document No." := CopyStr(RequiredText, 1, MaxStrLen(HeaderTemp."I2I External Document No."));

        HeaderTemp."I2I I6 VAT Code" := CopyStr(GetOptionalText(HeaderJson, 'vatPern'), 1, MaxStrLen(HeaderTemp."I2I I6 VAT Code"));
        HeaderTemp."I2I Location Code" := CopyStr(GetOptionalText(HeaderJson, 'location'), 1, MaxStrLen(HeaderTemp."I2I Location Code"));
        HeaderTemp."I2I Source System" := SourceSystem;
        HeaderTemp."I2I Correlation ID" := CopyStr(CorrelationId, 1, MaxStrLen(HeaderTemp."I2I Correlation ID"));
        HeaderTemp."I2I Integration Status" := Enum::"UFC SI Integration Status"::Open;
        HeaderTemp."I2I Received At" := CurrentDateTime();

        if not RootJson.Get('lines', JsonToken) then begin
            ErrorText := 'lines is missing from the i6 request payload.';
            exit(false);
        end;
        LinesJson := JsonToken.AsArray();
        if LinesJson.Count() = 0 then begin
            ErrorText := 'lines contains no sales invoice lines.';
            exit(false);
        end;

        for Index := 0 to LinesJson.Count() - 1 do begin
            LinesJson.Get(Index, JsonToken);
            LineJson := JsonToken.AsObject();
            LineTemp.Init();
            LineTemp."I2I Entry No." := Index + 1;
            LineTemp."I2I Header Entry No." := HeaderTemp."I2I Entry No.";
            if not GetRequiredInteger(LineJson, 'lineItemNumber', LineNo, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I I6 Line Item Number" := LineNo;
            if not GetRequiredText(LineJson, 'item', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Item No." := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Item No."));
            if not GetRequiredText(LineJson, 'description', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Description" := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Description"));
            if not GetRequiredText(LineJson, 'location', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Location Code" := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Location Code"));
            if not GetRequiredDecimal(LineJson, 'quantityOrdered', RequiredQuantity, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Quantity" := RequiredQuantity;
            if not GetRequiredText(LineJson, 'pricingUnitOfMeasure', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Unit of Measure Code" := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Unit of Measure Code"));
            if not GetRequiredText(LineJson, 'ticketNo', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Ticket No." := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Ticket No."));
            if not GetRequiredText(LineJson, 'destination', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Destination" := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Destination"));
            if not GetRequiredText(LineJson, 'aircraftRegistration', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Registration" := CopyStr(RequiredText, 1, MaxStrLen(LineTemp."I2I Registration"));
            LineTemp."I2I Flight No." := CopyStr(GetOptionalText(LineJson, 'flightCode'), 1, MaxStrLen(LineTemp."I2I Flight No."));
            LineTemp."I2I Aircraft Type" := CopyStr(GetOptionalText(LineJson, 'aircraftType'), 1, MaxStrLen(LineTemp."I2I Aircraft Type"));
            LineTemp."I2I Sub Customer" := 'NA';
            LineTemp."I2I Integration Status" := Enum::"UFC SI Integration Status"::Open;
            LineTemp.Insert();
        end;

        HeaderTemp.Insert();
        exit(true);
    end;

    local procedure ReadInboundJson(PayloadText: Text; var RootJson: JsonObject): Boolean
    var
        PayloadToken: JsonToken;
    begin
        if RootJson.ReadFrom(PayloadText) then
            exit(true);

        if not PayloadToken.ReadFrom(PayloadText) then
            exit(false);
        if not PayloadToken.IsValue() then
            exit(false);

        exit(RootJson.ReadFrom(PayloadToken.AsValue().AsText()));
    end;

    local procedure GetRequiredText(JsonObject: JsonObject; PropertyName: Text; var Value: Text; var ErrorText: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(Value);
        if not JsonObject.Get(PropertyName, JsonToken) then begin
            ErrorText := StrSubstNo('%1 is missing.', PropertyName);
            exit(false);
        end;

        Value := JsonToken.AsValue().AsText();
        if Value = '' then begin
            ErrorText := StrSubstNo('%1 is blank.', PropertyName);
            exit(false);
        end;

        exit(true);
    end;

    local procedure GetOptionalText(JsonObject: JsonObject; PropertyName: Text): Text
    var
        JsonToken: JsonToken;
    begin
        if JsonObject.Get(PropertyName, JsonToken) then
            exit(JsonToken.AsValue().AsText());
    end;

    local procedure GetRequiredInteger(JsonObject: JsonObject; PropertyName: Text; var Value: Integer; var ErrorText: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(Value);
        if not JsonObject.Get(PropertyName, JsonToken) then begin
            ErrorText := StrSubstNo('%1 is missing.', PropertyName);
            exit(false);
        end;

        Value := JsonToken.AsValue().AsInteger();
        if Value = 0 then begin
            ErrorText := StrSubstNo('%1 is zero or blank.', PropertyName);
            exit(false);
        end;

        exit(true);
    end;

    local procedure GetRequiredDecimal(JsonObject: JsonObject; PropertyName: Text; var Value: Decimal; var ErrorText: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        Clear(Value);
        if not JsonObject.Get(PropertyName, JsonToken) then begin
            ErrorText := StrSubstNo('%1 is missing.', PropertyName);
            exit(false);
        end;

        Value := JsonToken.AsValue().AsDecimal();
        if Value = 0 then begin
            ErrorText := StrSubstNo('%1 is zero or blank.', PropertyName);
            exit(false);
        end;

        exit(true);
    end;

    local procedure CheckDuplicateInvoice(InvoiceId: Code[20]; var ErrorText: Text): Boolean
    var
        HeaderStaging: Record "UFC SI Header Staging";
        SalesHeader: Record "Sales Header";
    begin
        HeaderStaging.SetRange("I2I I6 Invoice ID", InvoiceId);
        if HeaderStaging.FindFirst() then begin
            ErrorText := StrSubstNo('i6 invoice %1 already exists in staging.', InvoiceId);
            exit(false);
        end;

        if SalesHeader.Get(SalesHeader."Document Type"::Invoice, InvoiceId) then begin
            ErrorText := StrSubstNo('A Business Central sales invoice already exists for i6 invoice %1.', InvoiceId);
            exit(false);
        end;

        exit(true);
    end;

    local procedure StoreValidatedPayload(HeaderTemp: Record "UFC SI Header Staging" temporary; var LineTemp: Record "UFC SI Line Staging" temporary)
    var
        HeaderStaging: Record "UFC SI Header Staging";
        LineStaging: Record "UFC SI Line Staging";
    begin
        HeaderStaging.Init();
        HeaderStaging."I2I I6 Invoice ID" := HeaderTemp."I2I I6 Invoice ID";
        HeaderStaging."I2I Customer No." := HeaderTemp."I2I Customer No.";
        HeaderStaging."I2I Shipment Date" := HeaderTemp."I2I Shipment Date";
        HeaderStaging."I2I External Document No." := HeaderTemp."I2I External Document No.";
        HeaderStaging."I2I I6 VAT Code" := HeaderTemp."I2I I6 VAT Code";
        HeaderStaging."I2I Location Code" := HeaderTemp."I2I Location Code";
        HeaderStaging."I2I Integration Status" := Enum::"UFC SI Integration Status"::Open;
        HeaderStaging."I2I Received At" := HeaderTemp."I2I Received At";
        HeaderStaging."I2I Source System" := HeaderTemp."I2I Source System";
        HeaderStaging."I2I Correlation ID" := HeaderTemp."I2I Correlation ID";
        HeaderStaging.Insert(true);

        if LineTemp.FindSet() then
            repeat
                LineStaging.Init();
                LineStaging."I2I Header Entry No." := HeaderStaging."I2I Entry No.";
                LineStaging."I2I I6 Line Item Number" := LineTemp."I2I I6 Line Item Number";
                LineStaging."I2I Item No." := LineTemp."I2I Item No.";
                LineStaging."I2I Description" := LineTemp."I2I Description";
                LineStaging."I2I Location Code" := LineTemp."I2I Location Code";
                LineStaging."I2I Quantity" := LineTemp."I2I Quantity";
                LineStaging."I2I Unit of Measure Code" := LineTemp."I2I Unit of Measure Code";
                LineStaging."I2I Ticket No." := LineTemp."I2I Ticket No.";
                LineStaging."I2I Destination" := LineTemp."I2I Destination";
                LineStaging."I2I Registration" := LineTemp."I2I Registration";
                LineStaging."I2I Flight No." := LineTemp."I2I Flight No.";
                LineStaging."I2I Sub Customer" := LineTemp."I2I Sub Customer";
                LineStaging."I2I Aircraft Type" := LineTemp."I2I Aircraft Type";
                LineStaging."I2I Integration Status" := Enum::"UFC SI Integration Status"::Open;
                LineStaging.Insert(true);
            until LineTemp.Next() = 0;
    end;


    var
        ErrorMgt: Codeunit "UFC SI Error Mgt";
}
