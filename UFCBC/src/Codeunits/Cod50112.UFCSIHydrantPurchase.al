codeunit 50112 "UFC SI Hydrant Purchase"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"UFC SI Create Invoice", 'OnCreateHydrantPurchase', '', false, false)]
    local procedure OnCreateHydrantPurchase(var SalesHeader: Record "Sales Header"; HeaderStaging: Record "UFC SI Header Staging"; VendorNo: Code[20])
    var
        ErrorText: Text;
    begin
        if not ProcessHydrantPurchase(SalesHeader, HeaderStaging, VendorNo, ErrorText) then
            Error(ErrorText);
    end;

    [TryFunction]
    local procedure ProcessHydrantPurchase(var SalesHeader: Record "Sales Header"; HeaderStaging: Record "UFC SI Header Staging"; VendorNo: Code[20]; var ErrorText: Text)
    begin
        Clear(ErrorText);
        Clear(CreatedPurchaseOrderNo);
        ClearLastError();

        if not TryCreateHydrantPurchase(SalesHeader, HeaderStaging, VendorNo) then begin
            ErrorText := GetLastErrorText();
            CleanupFailedHydrantPurchase();
            Error(ErrorText);
        end;
    end;

    [TryFunction]
    local procedure TryCreateHydrantPurchase(SalesHeader: Record "Sales Header"; HeaderStaging: Record "UFC SI Header Staging"; VendorNo: Code[20])
    begin
        CreateHydrantPurchase(SalesHeader, HeaderStaging, VendorNo);
    end;

    local procedure CreateHydrantPurchase(SalesHeader: Record "Sales Header"; HeaderStaging: Record "UFC SI Header Staging"; VendorNo: Code[20])
    var
        SalesLine: Record "Sales Line";
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
    begin
        if HeaderStaging."I2I I6 Invoice ID" = '' then
            Error('The Hydrant Purchase Order cannot be created because the incoming i6 order number is blank.');

        if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, HeaderStaging."I2I I6 Invoice ID") then
            Error('The Hydrant Purchase Order %1 already exists. The incoming i6 order number must be unique for the Purchase Order.', HeaderStaging."I2I I6 Invoice ID");

        PurchaseHeader.Init();
        PurchaseHeader."Document Type" := PurchaseHeader."Document Type"::Order;
        PurchaseHeader."No." := HeaderStaging."I2I I6 Invoice ID";
        PurchaseHeader.Insert(true);
        CreatedPurchaseOrderNo := PurchaseHeader."No.";

        PurchaseHeader.Validate("Buy-from Vendor No.", VendorNo);
        PurchaseHeader.Validate("Order Date", HeaderStaging."I2I Shipment Date");
        PurchaseHeader.Validate("Document Date", HeaderStaging."I2I Shipment Date");
        PurchaseHeader.Validate("Posting Date", HeaderStaging."I2I Shipment Date");
        PurchaseHeader.Validate("Your Reference", SalesHeader."No.");
        PurchaseHeader.Modify(true);

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        if not SalesLine.FindSet() then
            Error('The Sales Invoice %1 has no lines for Hydrant Purchase Order creation.', SalesHeader."No.");

        repeat
            SalesLine.TestField(Type, SalesLine.Type::Item);
            SalesLine.TestField("No.");
            SalesLine.TestField(Quantity);
            SalesLine.TestField("Unit of Measure Code");
            SalesLine.TestField("Location Code");

            PurchaseLine.Init();
            PurchaseLine."Document Type" := PurchaseHeader."Document Type";
            PurchaseLine."Document No." := PurchaseHeader."No.";
            PurchaseLine."Line No." := SalesLine."Line No.";
            PurchaseLine.Insert(true);
            PurchaseLine.Validate(Type, PurchaseLine.Type::Item);
            PurchaseLine.Validate("No.", SalesLine."No.");
            PurchaseLine.Validate(Description, SalesLine.Description);
            PurchaseLine.Validate("Location Code", SalesLine."Location Code");
            PurchaseLine.Validate("Unit of Measure Code", SalesLine."Unit of Measure Code");
            PurchaseLine.Validate(Quantity, SalesLine.Quantity);
            PurchaseLine.Modify(true);
        until SalesLine.Next() = 0;
    end;

    local procedure CleanupFailedHydrantPurchase()
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        if (CreatedPurchaseOrderNo <> '') and
           PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, CreatedPurchaseOrderNo) then
            PurchaseHeader.Delete(true);

        Clear(CreatedPurchaseOrderNo);
    end;

    var
        CreatedPurchaseOrderNo: Code[20];
}
