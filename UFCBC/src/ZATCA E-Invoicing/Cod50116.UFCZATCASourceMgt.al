codeunit 50116 "UFC ZATCA Source Mgt"
{
    procedure CreateEntryFromPostedSalesInvoice(SalesInvoiceHeader: Record "Sales Invoice Header"; var ZatcaEntry: Record "UFC ZATCA Entry")
    var
        InvoiceObject: JsonObject;
        PayloadObject: JsonObject;
        PayloadText: Text;
        TotalNetAmount: Decimal;
        TotalGrossAmount: Decimal;
    begin
        EnsureNotQueued('Posted Sales Invoice', SalesInvoiceHeader."No.");
        BuildInvoiceHeader(
            InvoiceObject,
            SalesInvoiceHeader."No.",
            SalesInvoiceHeader."Posting Date",
            SalesInvoiceHeader."Due Date",
            SalesInvoiceHeader."Shipment Date",
            SalesInvoiceHeader."Currency Code",
            SalesInvoiceHeader."Currency Factor",
            SalesInvoiceHeader."Payment Method Code",
            'O',
            '',
            0D,
            '',
            SalesInvoiceHeader."Bill-to Name",
            SalesInvoiceHeader."VAT Registration No.",
            SalesInvoiceHeader."Bill-to Address",
            SalesInvoiceHeader."Bill-to Address 2",
            SalesInvoiceHeader."Bill-to City",
            SalesInvoiceHeader."Bill-to Post Code",
            SalesInvoiceHeader."Bill-to Country/Region Code");
        AddSalesInvoiceLines(InvoiceObject, SalesInvoiceHeader, TotalNetAmount, TotalGrossAmount);
        PayloadObject.Add('Invoice', InvoiceObject);
        PayloadObject.WriteTo(PayloadText);

        PayloadMgt.CreateEntryFromJson(PayloadText, ZatcaEntry);
        ZatcaEntry."Source Document Type" := 'Posted Sales Invoice';
        ZatcaEntry."Source Document No." := SalesInvoiceHeader."No.";
        ZatcaEntry."Customer No." := SalesInvoiceHeader."Bill-to Customer No.";
        ZatcaEntry.Modify(true);
        RefreshEntryDocumentAmount(ZatcaEntry);
    end;

    procedure CreateEntryFromPostedSalesCrMemo(SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var ZatcaEntry: Record "UFC ZATCA Entry")
    var
        InvoiceObject: JsonObject;
        PayloadObject: JsonObject;
        PayloadText: Text;
        OriginalInvoiceHeader: Record "Sales Invoice Header";
        OriginalInvoiceDate: Date;
        TotalNetAmount: Decimal;
        TotalGrossAmount: Decimal;
    begin
        EnsureNotQueued('Posted Sales Credit Memo', SalesCrMemoHeader."No.");
        if (SalesCrMemoHeader."Applies-to Doc. No." <> '') and OriginalInvoiceHeader.Get(SalesCrMemoHeader."Applies-to Doc. No.") then
            OriginalInvoiceDate := OriginalInvoiceHeader."Posting Date";

        BuildInvoiceHeader(
            InvoiceObject,
            SalesCrMemoHeader."No.",
            SalesCrMemoHeader."Posting Date",
            SalesCrMemoHeader."Due Date",
            SalesCrMemoHeader."Posting Date",
            SalesCrMemoHeader."Currency Code",
            SalesCrMemoHeader."Currency Factor",
            SalesCrMemoHeader."Payment Method Code",
            'N',
            SalesCrMemoHeader."Applies-to Doc. No.",
            OriginalInvoiceDate,
            SalesCrMemoHeader."Posting Description",
            SalesCrMemoHeader."Bill-to Name",
            SalesCrMemoHeader."VAT Registration No.",
            SalesCrMemoHeader."Bill-to Address",
            SalesCrMemoHeader."Bill-to Address 2",
            SalesCrMemoHeader."Bill-to City",
            SalesCrMemoHeader."Bill-to Post Code",
            SalesCrMemoHeader."Bill-to Country/Region Code");
        AddSalesCrMemoLines(InvoiceObject, SalesCrMemoHeader, TotalNetAmount, TotalGrossAmount);
        PayloadObject.Add('Invoice', InvoiceObject);
        PayloadObject.WriteTo(PayloadText);

        PayloadMgt.CreateEntryFromJson(PayloadText, ZatcaEntry);
        ZatcaEntry."Source Document Type" := 'Posted Sales Credit Memo';
        ZatcaEntry."Source Document No." := SalesCrMemoHeader."No.";
        ZatcaEntry."Customer No." := SalesCrMemoHeader."Bill-to Customer No.";
        ZatcaEntry.Modify(true);
        RefreshEntryDocumentAmount(ZatcaEntry);
    end;

    procedure RefreshEntryDocumentAmount(var ZatcaEntry: Record "UFC ZATCA Entry")
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        TotalNetAmount: Decimal;
        TotalGrossAmount: Decimal;
    begin
        case ZatcaEntry."Source Document Type" of
            'Posted Sales Invoice':
                if SalesInvoiceHeader.Get(ZatcaEntry."Source Document No.") then
                    CalculateSalesInvoiceTotals(SalesInvoiceHeader, TotalNetAmount, TotalGrossAmount)
                else
                    exit;
            'Posted Sales Credit Memo':
                if SalesCrMemoHeader.Get(ZatcaEntry."Source Document No.") then
                    CalculateSalesCrMemoTotals(SalesCrMemoHeader, TotalNetAmount, TotalGrossAmount)
                else
                    exit;
            else
                exit;
        end;

        ZatcaEntry."Document Amount" := TotalGrossAmount;
        ZatcaEntry."VAT Amount" := TotalGrossAmount - TotalNetAmount;
        ZatcaEntry.Modify(true);
    end;

    local procedure BuildInvoiceHeader(var InvoiceObject: JsonObject; InvoiceNo: Code[20]; PostingDate: Date; DueDate: Date; DeliveryDate: Date; CurrencyCode: Code[10]; CurrencyFactor: Decimal; PaymentMethodCode: Code[10]; InvoicePurpose: Code[1]; ReferenceInvoiceNo: Code[20]; ReferenceInvoiceDate: Date; CorrectionReason: Text; BuyerName: Text; BuyerTaxId: Text; BuyerStreet: Text; BuyerDistrict: Text; BuyerCity: Text; BuyerPostCode: Code[20]; BuyerCountryCode: Code[10])
    var
        CompanyInformation: Record "Company Information";
        Setup: Record "UFC ZATCA Setup";
        CurrencyText: Text;
        InvoiceCategory: Text;
        ExchangeRate: Decimal;
    begin
        if not CompanyInformation.Get() then
            CompanyInformation.Init();
        if not Setup.Get('SETUP') then
            Setup.Init();
        CurrencyText := CurrencyCode;
        if CurrencyText = '' then
            CurrencyText := 'SAR';
        if BuyerTaxId = '' then
            InvoiceCategory := 'B2C'
        else
            InvoiceCategory := 'B2B';
        ExchangeRate := CurrencyFactor;
        if ExchangeRate = 0 then
            ExchangeRate := 1;

        InvoiceObject.Add('InvoiceNumber', InvoiceNo);
        InvoiceObject.Add('InvoiceIssueDate', FormatDate(PostingDate));
        InvoiceObject.Add('InvoiceDueDate', FormatDate(DueDate));
        InvoiceObject.Add('InvoiceType', InvoiceCategory);
        InvoiceObject.Add('InvoicePurposeCoded', InvoicePurpose);
        InvoiceObject.Add('RefInvoiceNumber', ReferenceInvoiceNo);
        InvoiceObject.Add('RefInvoiceDate', FormatDate(ReferenceInvoiceDate));
        InvoiceObject.Add('ReasonForCorrection', CorrectionReason);
        InvoiceObject.Add('ActualDeliveryDate', FormatDate(DeliveryDate));
        InvoiceObject.Add('BillingReference', '');
        InvoiceObject.Add('TransactionFlag', '');
        InvoiceObject.Add('InvoiceCurrencyCode', CurrencyText);
        InvoiceObject.Add('DocumentCurrencyCode', CurrencyText);
        InvoiceObject.Add('ExchangeRate', ExchangeRate);
        InvoiceObject.Add('SourceCurrencyBaseRate', 1);
        InvoiceObject.Add('Paymentcode', PaymentMethodCode);
        InvoiceObject.Add('PaymentMethod', PaymentMethodCode);
        AddParty(InvoiceObject, 'SellerParty', CompanyInformation.Name, CompanyInformation."VAT Registration No.", CompanyInformation."Registration No.", CompanyInformation.Address, Setup."Seller Building No.", Setup."Seller District", CompanyInformation.City, CompanyInformation."Post Code", CompanyInformation."Country/Region Code");
        AddParty(InvoiceObject, 'BuyerParty', BuyerName, BuyerTaxId, '', BuyerStreet, '', BuyerDistrict, BuyerCity, BuyerPostCode, BuyerCountryCode);
    end;

    local procedure AddSalesInvoiceLines(var InvoiceObject: JsonObject; SalesInvoiceHeader: Record "Sales Invoice Header"; var TotalNetAmount: Decimal; var TotalGrossAmount: Decimal)
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
    begin
        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        CalculateSalesInvoiceTotals(SalesInvoiceHeader, TotalNetAmount, TotalGrossAmount);
        AddInvoiceLines(InvoiceObject, SalesInvoiceLine, TotalNetAmount, TotalGrossAmount);
    end;

    local procedure AddSalesCrMemoLines(var InvoiceObject: JsonObject; SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var TotalNetAmount: Decimal; var TotalGrossAmount: Decimal)
    var
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
    begin
        SalesCrMemoLine.SetRange("Document No.", SalesCrMemoHeader."No.");
        CalculateSalesCrMemoTotals(SalesCrMemoHeader, TotalNetAmount, TotalGrossAmount);
        AddCreditMemoLines(InvoiceObject, SalesCrMemoLine, TotalNetAmount, TotalGrossAmount);
    end;

    local procedure CalculateSalesInvoiceTotals(SalesInvoiceHeader: Record "Sales Invoice Header"; var TotalNetAmount: Decimal; var TotalGrossAmount: Decimal)
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
    begin
        Clear(TotalNetAmount);
        Clear(TotalGrossAmount);
        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        if SalesInvoiceLine.FindSet() then
            repeat
                TotalNetAmount += SalesInvoiceLine."Line Amount";
                TotalGrossAmount += SalesInvoiceLine."Amount Including VAT";
            until SalesInvoiceLine.Next() = 0;
    end;

    local procedure CalculateSalesCrMemoTotals(SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var TotalNetAmount: Decimal; var TotalGrossAmount: Decimal)
    var
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
    begin
        Clear(TotalNetAmount);
        Clear(TotalGrossAmount);
        SalesCrMemoLine.SetRange("Document No.", SalesCrMemoHeader."No.");
        if SalesCrMemoLine.FindSet() then
            repeat
                TotalNetAmount += SalesCrMemoLine."Line Amount";
                TotalGrossAmount += SalesCrMemoLine."Amount Including VAT";
            until SalesCrMemoLine.Next() = 0;
    end;

    local procedure AddInvoiceLines(var InvoiceObject: JsonObject; var SalesInvoiceLine: Record "Sales Invoice Line"; TotalNet: Decimal; TotalGross: Decimal)
    var
        ItemArray: JsonArray;
        TaxArray: JsonArray;
        ItemObject: JsonObject;
        TaxObject: JsonObject;
    begin
        if SalesInvoiceLine.FindSet() then
            repeat
                AddLine(ItemObject, TaxObject, ItemArray, TaxArray, SalesInvoiceLine."No.", SalesInvoiceLine.Description, SalesInvoiceLine."Unit of Measure", SalesInvoiceLine.Quantity, SalesInvoiceLine."Unit Price", SalesInvoiceLine."Line Amount", SalesInvoiceLine."Amount Including VAT", SalesInvoiceLine."VAT %");
            until SalesInvoiceLine.Next() = 0;
        AddLinesToInvoice(InvoiceObject, ItemArray, TaxArray, TotalNet, TotalGross);
    end;

    local procedure AddCreditMemoLines(var InvoiceObject: JsonObject; var SalesCrMemoLine: Record "Sales Cr.Memo Line"; TotalNet: Decimal; TotalGross: Decimal)
    var
        ItemArray: JsonArray;
        TaxArray: JsonArray;
        ItemObject: JsonObject;
        TaxObject: JsonObject;
    begin
        if SalesCrMemoLine.FindSet() then
            repeat
                AddLine(ItemObject, TaxObject, ItemArray, TaxArray, SalesCrMemoLine."No.", SalesCrMemoLine.Description, SalesCrMemoLine."Unit of Measure", SalesCrMemoLine.Quantity, SalesCrMemoLine."Unit Price", SalesCrMemoLine."Line Amount", SalesCrMemoLine."Amount Including VAT", SalesCrMemoLine."VAT %");
            until SalesCrMemoLine.Next() = 0;
        AddLinesToInvoice(InvoiceObject, ItemArray, TaxArray, TotalNet, TotalGross);
    end;

    local procedure AddLine(var ItemObject: JsonObject; var TaxObject: JsonObject; var ItemArray: JsonArray; var TaxArray: JsonArray; ItemId: Code[20]; Description: Text; UnitOfMeasure: Text; Quantity: Decimal; UnitPrice: Decimal; NetAmount: Decimal; GrossAmount: Decimal; VatPercent: Decimal)
    var
        TaxAmount: Decimal;
        TaxCategory: Text;
    begin
        Clear(ItemObject);
        Clear(TaxObject);
        TaxAmount := GrossAmount - NetAmount;
        if VatPercent = 0 then
            TaxCategory := 'Z'
        else
            TaxCategory := 'S';

        ItemObject.Add('ItemId', ItemId);
        ItemObject.Add('SellersItemID', ItemId);
        ItemObject.Add('Name', Description);
        ItemObject.Add('ArabicName', '');
        ItemObject.Add('UnitOfMeasure', UnitOfMeasure);
        ItemObject.Add('QuantityValue', Quantity);
        ItemObject.Add('UnitNetPrice', UnitPrice);
        ItemObject.Add('MonetaryNetValue', NetAmount);
        ItemObject.Add('MonetaryGrossValue', GrossAmount);
        ItemObject.Add('TaxCategoryCoded', TaxCategory);
        ItemObject.Add('TaxPercent', VatPercent);
        ItemObject.Add('TaxAmount', TaxAmount);
        ItemObject.Add('TaxExemptionReason', '');
        ItemObject.Add('TaxExemptionReasonCode', '');
        ItemArray.Add(ItemObject.Clone().AsObject());

        TaxObject.Add('TaxPercent', VatPercent);
        TaxObject.Add('TotalTaxableAmount', NetAmount);
        TaxObject.Add('TotalTaxAmount', TaxAmount);
        TaxArray.Add(TaxObject.Clone().AsObject());
    end;

    local procedure AddLinesToInvoice(var InvoiceObject: JsonObject; var ItemArray: JsonArray; var TaxArray: JsonArray; TotalNet: Decimal; TotalGross: Decimal)
    var
        InvoiceLineObject: JsonObject;
        SummaryObject: JsonObject;
    begin
        InvoiceLineObject.Add('Item', ItemArray);
        SummaryObject.Add('TotalNetPrice', TotalNet);
        SummaryObject.Add('TotalGrossValue', TotalGross);
        InvoiceObject.Add('InvoiceLine', InvoiceLineObject);
        InvoiceObject.Add('Summary', SummaryObject);
        InvoiceObject.Add('Tax', TaxArray);
    end;

    local procedure AddParty(var InvoiceObject: JsonObject; PropertyName: Text; Name: Text; TaxId: Text; OtherId: Text; Street: Text; BuildingNo: Text; CitySubdivisionName: Text; City: Text; PostalCode: Text; CountryCode: Text)
    var
        PartyObject: JsonObject;
        AddressObject: JsonObject;
    begin
        AddressObject.Add('State', '');
        AddressObject.Add('BuildingNo', BuildingNo);
        AddressObject.Add('CitySubvisionName', CitySubdivisionName);
        AddressObject.Add('Street', Street);
        AddressObject.Add('PostalCode', PostalCode);
        AddressObject.Add('City', City);
        AddressObject.Add('CountryCode', CountryCode);
        PartyObject.Add('Name', Name);
        PartyObject.Add('TaxID', TaxId);
        PartyObject.Add('OtherID', OtherId);
        PartyObject.Add('Address', AddressObject);
        InvoiceObject.Add(PropertyName, PartyObject);
    end;

    local procedure EnsureNotQueued(SourceDocumentType: Text; SourceDocumentNo: Code[20])
    var
        ZatcaEntry: Record "UFC ZATCA Entry";
    begin
        ZatcaEntry.SetRange("Source Document Type", SourceDocumentType);
        ZatcaEntry.SetRange("Source Document No.", SourceDocumentNo);
        if ZatcaEntry.FindFirst() then
            Error(AlreadyQueuedErr, SourceDocumentType, SourceDocumentNo, ZatcaEntry."Entry No.");
    end;

    local procedure FormatDate(Value: Date): Text
    begin
        if Value = 0D then
            exit('');
        exit(Format(Value, 0, '<Year4>-<Month,2>-<Day,2>'));
    end;

    var
        PayloadMgt: Codeunit "UFC ZATCA Payload Mgt";
        AlreadyQueuedErr: Label 'A ZATCA entry already exists for %1 %2 (entry %3).';
}
