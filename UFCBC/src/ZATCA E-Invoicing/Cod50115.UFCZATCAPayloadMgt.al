codeunit 50115 "UFC ZATCA Payload Mgt"
{
    procedure CreateEntryFromJson(PayloadText: Text; var ZatcaEntry: Record "UFC ZATCA Entry")
    var
        RootObject: JsonObject;
        InvoiceObject: JsonObject;
        SummaryObject: JsonObject;
        BuyerObject: JsonObject;
        JsonToken: JsonToken;
        InvoiceNumber: Text;
        InvoiceCategory: Text;
        InvoicePurpose: Text;
        CurrencyCode: Text;
        BuyerName: Text;
        ValidationError: Text;
        TotalNetAmount: Decimal;
        TotalGrossAmount: Decimal;
        TotalTaxAmount: Decimal;
    begin
        if not RootObject.ReadFrom(PayloadText) then
            Error(InvalidJsonErr);

        if not RootObject.Get('Invoice', JsonToken) then
            Error(MissingInvoiceObjectErr);
        if not JsonToken.IsObject() then
            Error(MissingInvoiceObjectErr);
        InvoiceObject := JsonToken.AsObject();

        GetText(InvoiceObject, 'InvoiceNumber', InvoiceNumber);
        GetText(InvoiceObject, 'InvoiceType', InvoiceCategory);
        GetText(InvoiceObject, 'InvoicePurposeCoded', InvoicePurpose);
        GetText(InvoiceObject, 'DocumentCurrencyCode', CurrencyCode);

        if InvoiceObject.Get('BuyerParty', JsonToken) then
            if JsonToken.IsObject() then begin
                BuyerObject := JsonToken.AsObject();
                GetText(BuyerObject, 'Name', BuyerName);
            end;

        ZatcaEntry.Init();
        ZatcaEntry."Source Document Type" := 'JSON payload';
        ZatcaEntry."Source Document No." := CopyStr(InvoiceNumber, 1, MaxStrLen(ZatcaEntry."Source Document No."));
        ZatcaEntry."Invoice Number" := CopyStr(InvoiceNumber, 1, MaxStrLen(ZatcaEntry."Invoice Number"));
        ZatcaEntry."Customer Name" := CopyStr(BuyerName, 1, MaxStrLen(ZatcaEntry."Customer Name"));
        ZatcaEntry."Invoice Category" := CopyStr(UpperCase(InvoiceCategory), 1, MaxStrLen(ZatcaEntry."Invoice Category"));
        ZatcaEntry."Invoice Purpose" := CopyStr(UpperCase(InvoicePurpose), 1, MaxStrLen(ZatcaEntry."Invoice Purpose"));
        ZatcaEntry."Currency Code" := CopyStr(UpperCase(CurrencyCode), 1, MaxStrLen(ZatcaEntry."Currency Code"));
        ZatcaEntry."Queued At" := CurrentDateTime();

        if InvoiceObject.Get('Summary', JsonToken) then
            if JsonToken.IsObject() then begin
                SummaryObject := JsonToken.AsObject();
                GetDecimal(SummaryObject, 'TotalNetPrice', TotalNetAmount);
                GetDecimal(SummaryObject, 'TotalGrossValue', TotalGrossAmount);
                GetDecimal(SummaryObject, 'TotalTaxAmount', TotalTaxAmount);
                ZatcaEntry."Document Amount" := TotalGrossAmount;
                if TotalTaxAmount <> 0 then
                    ZatcaEntry."VAT Amount" := TotalTaxAmount
                else
                    ZatcaEntry."VAT Amount" := TotalGrossAmount - TotalNetAmount;
            end;

        ValidatePayload(InvoiceObject, InvoiceNumber, InvoiceCategory, InvoicePurpose, CurrencyCode, ValidationError);
        if ValidationError = '' then
            ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::ReadyToSubmit
        else begin
            ZatcaEntry.Status := Enum::"UFC ZATCA Entry Status"::Draft;
            ZatcaEntry."Error Message" := CopyStr(ValidationError, 1, MaxStrLen(ZatcaEntry."Error Message"));
        end;

        ZatcaEntry.SetRequestPayload(PayloadText);
        ZatcaEntry.Insert(true);
    end;

    local procedure ValidatePayload(InvoiceObject: JsonObject; InvoiceNumber: Text; InvoiceCategory: Text; InvoicePurpose: Text; CurrencyCode: Text; var ValidationError: Text)
    var
        JsonToken: JsonToken;
        BuyerObject: JsonObject;
        BuyerName: Text;
        BuyerTaxId: Text;
        BuyerOtherId: Text;
        SellerObject: JsonObject;
        SellerName: Text;
        SellerTaxId: Text;
        ReferenceInvoiceNo: Text;
        ReferenceInvoiceDate: Text;
        CorrectionReason: Text;
    begin
        Clear(ValidationError);
        AddError(InvoiceNumber = '', 'InvoiceNumber is mandatory.', ValidationError);
        AddError((UpperCase(InvoiceCategory) <> 'B2B') and (UpperCase(InvoiceCategory) <> 'B2C'), 'InvoiceType must be B2B or B2C.', ValidationError);
        AddError((UpperCase(InvoicePurpose) <> 'O') and (UpperCase(InvoicePurpose) <> 'N') and (UpperCase(InvoicePurpose) <> 'B') and (UpperCase(InvoicePurpose) <> 'A'), 'InvoicePurposeCoded must be O, N, B, or A.', ValidationError);
        AddError(CurrencyCode = '', 'DocumentCurrencyCode is mandatory.', ValidationError);

        if InvoiceObject.Get('SellerParty', JsonToken) and JsonToken.IsObject() then begin
            SellerObject := JsonToken.AsObject();
            GetText(SellerObject, 'Name', SellerName);
            GetText(SellerObject, 'TaxID', SellerTaxId);
        end;
        AddError(SellerName = '', 'SellerParty.Name is mandatory.', ValidationError);
        AddError(SellerTaxId = '', 'SellerParty.TaxID is mandatory.', ValidationError);

        if (UpperCase(InvoicePurpose) = 'N') or (UpperCase(InvoicePurpose) = 'B') then begin
            GetText(InvoiceObject, 'RefInvoiceNumber', ReferenceInvoiceNo);
            GetText(InvoiceObject, 'RefInvoiceDate', ReferenceInvoiceDate);
            GetText(InvoiceObject, 'ReasonForCorrection', CorrectionReason);
            AddError(ReferenceInvoiceNo = '', 'RefInvoiceNumber is mandatory for credit and debit notes.', ValidationError);
            AddError(ReferenceInvoiceDate = '', 'RefInvoiceDate is mandatory for credit and debit notes.', ValidationError);
            AddError(CorrectionReason = '', 'ReasonForCorrection is mandatory for credit and debit notes.', ValidationError);
        end;

        if UpperCase(InvoiceCategory) = 'B2B' then begin
            if InvoiceObject.Get('BuyerParty', JsonToken) and JsonToken.IsObject() then begin
                BuyerObject := JsonToken.AsObject();
                GetText(BuyerObject, 'Name', BuyerName);
                GetText(BuyerObject, 'TaxID', BuyerTaxId);
                GetText(BuyerObject, 'OtherID', BuyerOtherId);
            end;
            AddError(BuyerName = '', 'BuyerParty.Name is mandatory for B2B invoices.', ValidationError);
            AddError((BuyerTaxId = '') and (BuyerOtherId = ''), 'BuyerParty.TaxID or BuyerParty.OtherID is mandatory for B2B invoices.', ValidationError);
        end;
    end;

    local procedure AddError(IsInvalid: Boolean; ErrorText: Text; var ValidationError: Text)
    begin
        if not IsInvalid then
            exit;

        if ValidationError <> '' then
            ValidationError += ' ';
        ValidationError += ErrorText;
    end;

    local procedure GetText(SourceObject: JsonObject; PropertyName: Text; var Value: Text)
    var
        JsonToken: JsonToken;
    begin
        Clear(Value);
        if not SourceObject.Get(PropertyName, JsonToken) then
            exit;
        if not JsonToken.IsValue() then
            exit;
        Value := JsonToken.AsValue().AsText();
    end;

    local procedure GetDecimal(SourceObject: JsonObject; PropertyName: Text; var Value: Decimal)
    var
        JsonToken: JsonToken;
        JsonValue: JsonValue;
    begin
        Clear(Value);
        if not SourceObject.Get(PropertyName, JsonToken) then
            exit;
        if not JsonToken.IsValue() then
            exit;
        JsonValue := JsonToken.AsValue();
        if JsonValue.IsNull() then
            exit;
        if not TryGetDecimal(JsonValue, Value) then
            Clear(Value);
    end;

    [TryFunction]
    local procedure TryGetDecimal(JsonValue: JsonValue; var Value: Decimal)
    begin
        Value := JsonValue.AsDecimal();
    end;

    var
        InvalidJsonErr: Label 'The uploaded file is not valid JSON.';
        MissingInvoiceObjectErr: Label 'The JSON payload must contain an Invoice object.';
}
