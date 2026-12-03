codeunit 50108 "UFC PO Import Mgt"
{
    procedure ReceivePurchaseOrder(payload: Text): Text
    var
        Setup: Record "UFC SI Integration Setup";
        HeaderTemp: Record "UFC PO Header Staging" temporary;
        LineTemp: Record "UFC PO Line Staging" temporary;
        CorrelationId: Text;
        ErrorText: Text;
    begin
        EnsureSetup(Setup);
        CorrelationId := Format(CreateGuid());

        if not Setup."I2I PO Inbound Service Enabled" then
            LogInboundErrorAndFail(Setup, Enum::"UFC PO Error Stage"::Endpoint, '', CorrelationId, 'The UFC i6 purchase inbound service is disabled.');

        if not BuildValidatedPayload(payload, Setup."I2I Default Source System", CorrelationId, HeaderTemp, LineTemp, ErrorText) then
            LogInboundErrorAndFail(Setup, Enum::"UFC PO Error Stage"::MandatoryValidation, HeaderTemp."I2I I6 Order Number", CorrelationId, ErrorText);

        if not CheckDuplicateOrder(HeaderTemp."I2I I6 Order Number", ErrorText) then
            LogInboundErrorAndFail(Setup, Enum::"UFC PO Error Stage"::Staging, HeaderTemp."I2I I6 Order Number", CorrelationId, ErrorText);

        StoreValidatedPayload(HeaderTemp, LineTemp);
        UpdateReceipt(Setup, StrSubstNo('Received and staged i6 purchase order %1.', HeaderTemp."I2I I6 Order Number"));
        exit(BuildSuccessResponse(HeaderTemp, CorrelationId));
    end;

    local procedure LogInboundErrorAndFail(var Setup: Record "UFC SI Integration Setup"; ErrorStage: Enum "UFC PO Error Stage"; OrderNo: Code[20]; CorrelationId: Text; ErrorText: Text)
    begin
        ErrorMgt.LogError(ErrorStage, OrderNo, 0, CorrelationId, ErrorText);
        UpdateReceipt(Setup, ErrorText);
        Commit();
        Error(ErrorText);
    end;

    local procedure BuildSuccessResponse(HeaderTemp: Record "UFC PO Header Staging" temporary; CorrelationId: Text): Text
    var
        ResponseJson: JsonObject;
        ResponseText: Text;
    begin
        ResponseJson.Add('status', 'Accepted');
        ResponseJson.Add('message', 'Mandatory validation passed and the purchase order was stored in staging.');
        ResponseJson.Add('i6OrderNumber', HeaderTemp."I2I I6 Order Number");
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

    local procedure UpdateReceipt(var Setup: Record "UFC SI Integration Setup"; ReceiptMessage: Text)
    begin
        Setup."I2I Last PO Receipt At" := CurrentDateTime();
        Setup."I2I Last PO Receipt Message" := CopyStr(ReceiptMessage, 1, MaxStrLen(Setup."I2I Last PO Receipt Message"));
        Setup.Modify(true);
    end;

    local procedure BuildValidatedPayload(PayloadText: Text; SourceSystem: Code[20]; CorrelationId: Text; var HeaderTemp: Record "UFC PO Header Staging" temporary; var LineTemp: Record "UFC PO Line Staging" temporary; var ErrorText: Text): Boolean
    var
        RootJson: JsonObject;
        HeaderJson: JsonObject;
        LineJson: JsonObject;
        LinesJson: JsonArray;
        JsonToken: JsonToken;
        PurchaseOrderDateText: Text;
        RequiredText: Text;
        RequiredQuantity: Decimal;
        LineNo: Integer;
        Index: Integer;
    begin
        Clear(ErrorText);
        HeaderTemp.DeleteAll();
        LineTemp.DeleteAll();

        if not ReadInboundJson(PayloadText, RootJson) then begin
            ErrorText := 'The i6 purchase order payload is not valid JSON.';
            exit(false);
        end;

        if not RootJson.Get('header', JsonToken) then begin
            ErrorText := 'header is missing from the i6 purchase order payload.';
            exit(false);
        end;
        HeaderJson := JsonToken.AsObject();

        HeaderTemp.Init();
        HeaderTemp."I2I Entry No." := 1;
        if not GetRequiredText(HeaderJson, 'orderNumber', RequiredText, ErrorText) then
            exit(false);
        if not CheckFieldLength('header.orderNumber', RequiredText, MaxStrLen(HeaderTemp."I2I I6 Order Number"), ErrorText) then
            exit(false);
        HeaderTemp."I2I I6 Order Number" := RequiredText;

        if not GetRequiredText(HeaderJson, 'vendorNumber', RequiredText, ErrorText) then
            exit(false);
        if not CheckFieldLength('header.vendorNumber', RequiredText, MaxStrLen(HeaderTemp."I2I Vendor No."), ErrorText) then
            exit(false);
        HeaderTemp."I2I Vendor No." := RequiredText;

        if not GetRequiredText(HeaderJson, 'poDate', PurchaseOrderDateText, ErrorText) then
            exit(false);
        if not Evaluate(HeaderTemp."I2I Document Date", PurchaseOrderDateText) then begin
            ErrorText := 'header.poDate is not a valid date.';
            exit(false);
        end;

        HeaderTemp."I2I Source System" := SourceSystem;
        HeaderTemp."I2I Correlation ID" := CopyStr(CorrelationId, 1, MaxStrLen(HeaderTemp."I2I Correlation ID"));
        HeaderTemp."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
        HeaderTemp."I2I Received At" := CurrentDateTime();

        if not RootJson.Get('lines', JsonToken) then begin
            ErrorText := 'lines is missing from the i6 purchase order payload.';
            exit(false);
        end;
        LinesJson := JsonToken.AsArray();
        if LinesJson.Count() = 0 then begin
            ErrorText := 'lines contains no purchase order lines.';
            exit(false);
        end;

        for Index := 0 to LinesJson.Count() - 1 do begin
            LinesJson.Get(Index, JsonToken);
            LineJson := JsonToken.AsObject();
            LineTemp.Init();
            LineTemp."I2I Entry No." := Index + 1;
            LineTemp."I2I Header Entry No." := HeaderTemp."I2I Entry No.";

            if not GetRequiredInteger(LineJson, 'lineNo', LineNo, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I I6 Line No." := LineNo;

            if not GetRequiredText(LineJson, 'item', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            if not CheckFieldLength('lines.item', RequiredText, MaxStrLen(LineTemp."I2I Item No."), ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Item No." := RequiredText;

            if not GetRequiredText(LineJson, 'location', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            if not CheckFieldLength('lines.location', RequiredText, MaxStrLen(LineTemp."I2I Location Code"), ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Location Code" := RequiredText;

            if not GetRequiredDecimal(LineJson, 'quantityRecieved', RequiredQuantity, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Quantity" := RequiredQuantity;

            if not GetRequiredText(LineJson, 'unitOfMeasure', RequiredText, ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            if not CheckFieldLength('lines.unitOfMeasure', RequiredText, MaxStrLen(LineTemp."I2I Unit of Measure Code"), ErrorText) then begin
                ErrorText := StrSubstNo('lines[%1]: %2', Index + 1, ErrorText);
                exit(false);
            end;
            LineTemp."I2I Unit of Measure Code" := RequiredText;
            LineTemp."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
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
        exit(true);
    end;

    local procedure CheckFieldLength(FieldName: Text; Value: Text; MaximumLength: Integer; var ErrorText: Text): Boolean
    begin
        if StrLen(Value) <= MaximumLength then
            exit(true);

        ErrorText := StrSubstNo('%1 exceeds the maximum length of %2.', FieldName, MaximumLength);
        exit(false);
    end;

    local procedure CheckDuplicateOrder(OrderNo: Code[20]; var ErrorText: Text): Boolean
    var
        HeaderStaging: Record "UFC PO Header Staging";
        PurchaseHeader: Record "Purchase Header";
    begin
        HeaderStaging.SetRange("I2I I6 Order Number", OrderNo);
        if HeaderStaging.FindFirst() then begin
            ErrorText := StrSubstNo('i6 purchase order %1 already exists in staging.', OrderNo);
            exit(false);
        end;

        if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, OrderNo) then begin
            ErrorText := StrSubstNo('A Business Central purchase order already exists for i6 order %1.', OrderNo);
            exit(false);
        end;

        exit(true);
    end;

    local procedure StoreValidatedPayload(HeaderTemp: Record "UFC PO Header Staging" temporary; var LineTemp: Record "UFC PO Line Staging" temporary)
    var
        HeaderStaging: Record "UFC PO Header Staging";
        LineStaging: Record "UFC PO Line Staging";
    begin
        HeaderStaging.Init();
        HeaderStaging."I2I I6 Order Number" := HeaderTemp."I2I I6 Order Number";
        HeaderStaging."I2I Vendor No." := HeaderTemp."I2I Vendor No.";
        HeaderStaging."I2I Document Date" := HeaderTemp."I2I Document Date";
        HeaderStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
        HeaderStaging."I2I Received At" := HeaderTemp."I2I Received At";
        HeaderStaging."I2I Source System" := HeaderTemp."I2I Source System";
        HeaderStaging."I2I Correlation ID" := HeaderTemp."I2I Correlation ID";
        HeaderStaging.Insert(true);

        if LineTemp.FindSet() then
            repeat
                LineStaging.Init();
                LineStaging."I2I Header Entry No." := HeaderStaging."I2I Entry No.";
                LineStaging."I2I I6 Line No." := LineTemp."I2I I6 Line No.";
                LineStaging."I2I Item No." := LineTemp."I2I Item No.";
                LineStaging."I2I Location Code" := LineTemp."I2I Location Code";
                LineStaging."I2I Quantity" := LineTemp."I2I Quantity";
                LineStaging."I2I Unit of Measure Code" := LineTemp."I2I Unit of Measure Code";
                LineStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
                LineStaging.Insert(true);
            until LineTemp.Next() = 0;
    end;

    var
        ErrorMgt: Codeunit "UFC PO Error Mgt";
}
