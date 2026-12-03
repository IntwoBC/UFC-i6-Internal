codeunit 50109 "UFC PO Create Order"
{
    procedure CreatePurchaseOrder(var HeaderStaging: Record "UFC PO Header Staging"; var ErrorText: Text): Boolean
    begin
        Clear(ErrorText);
        ClearLastError();

        if TryCreatePurchaseOrder(HeaderStaging) then
            exit(true);

        ErrorText := GetLastErrorText();
        exit(false);
    end;

    procedure ReleasePurchaseOrder(HeaderStaging: Record "UFC PO Header Staging"; var ErrorText: Text): Boolean
    begin
        Clear(ErrorText);
        ClearLastError();

        if TryReleasePurchaseOrder(HeaderStaging) then
            exit(true);

        ErrorText := GetLastErrorText();
        exit(false);
    end;

    procedure PreviewPurchaseReceipt(HeaderStaging: Record "UFC PO Header Staging"; var ErrorText: Text): Boolean
    begin
        Clear(ErrorText);
        ClearLastError();

        if TryPreviewReceipt(HeaderStaging) then
            exit(true);

        ErrorText := GetLastErrorText();
        if IsPreviewModeCompletion(ErrorText) then begin
            Clear(ErrorText);
            exit(true);
        end;

        exit(false);
    end;

    procedure PostPurchaseReceipt(HeaderStaging: Record "UFC PO Header Staging"; var ErrorText: Text): Boolean
    begin
        Clear(ErrorText);
        ClearLastError();

        if TryPostReceipt(HeaderStaging) then
            exit(true);

        ErrorText := GetLastErrorText();
        exit(false);
    end;

    procedure CleanupFailedPurchaseOrder(var HeaderStaging: Record "UFC PO Header Staging"; var CleanupDetails: Text)
    var
        PurchHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        PurchaseOrderNo: Code[20];
    begin
        Clear(CleanupDetails);
        PurchaseOrderNo := HeaderStaging."I2I Target Purchase Order No.";
        if PurchaseOrderNo = '' then
            PurchaseOrderNo := HeaderStaging."I2I I6 Order Number";

        PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
        PurchaseLine.SetRange("Document No.", PurchaseOrderNo);
        PurchaseLine.SetFilter("Quantity Received", '<>%1', 0);
        if PurchaseLine.FindFirst() then begin
            CleanupDetails := StrSubstNo('Purchase order %1 was retained because line %2 already has received quantity %3 (Qty. Rcd. Not Invoiced: %4). Review or undo the posted receipt before retrying.', PurchaseOrderNo, PurchaseLine."Line No.", PurchaseLine."Quantity Received", PurchaseLine."Qty. Rcd. Not Invoiced");
            exit;
        end;

        if PurchHeader.Get(PurchHeader."Document Type"::Order, PurchaseOrderNo) then begin
            ClearLastError();
            if not TryDeletePurchaseOrder(PurchHeader) then begin
                CleanupDetails := StrSubstNo('Purchase order %1 could not be deleted during cleanup. Details: %2', PurchaseOrderNo, GetLastErrorText());
                exit;
            end;
            CleanupDetails := StrSubstNo('Purchase order %1 was deleted during cleanup.', PurchaseOrderNo);
        end else
            CleanupDetails := StrSubstNo('No unposted purchase order remained for %1.', PurchaseOrderNo);

        HeaderStaging."I2I Target Purchase Order No." := '';
        HeaderStaging.Modify(true);
    end;

    [TryFunction]
    local procedure TryDeletePurchaseOrder(var PurchHeader: Record "Purchase Header")
    begin
        PurchHeader.Delete(true);
    end;

    [TryFunction]
    local procedure TryCreatePurchaseOrder(var HeaderStaging: Record "UFC PO Header Staging")
    begin
        BuildPurchaseOrder(HeaderStaging);
    end;

    local procedure BuildPurchaseOrder(var HeaderStaging: Record "UFC PO Header Staging")
    var
        LineStaging: Record "UFC PO Line Staging";
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        NextLineNo: Integer;
    begin
        PurchaseHeader.Init();
        PurchaseHeader."Document Type" := PurchaseHeader."Document Type"::Order;
        PurchaseHeader."No." := HeaderStaging."I2I I6 Order Number";
        PurchaseHeader.Insert(true);
        PurchaseHeader.Validate("Buy-from Vendor No.", HeaderStaging."I2I Vendor No.");
        PurchaseHeader.Validate("Document Date", HeaderStaging."I2I Document Date");
        PurchaseHeader.Validate("Posting Date", HeaderStaging."I2I Document Date");
        PurchaseHeader.Modify(true);

        LineStaging.SetRange("I2I Header Entry No.", HeaderStaging."I2I Entry No.");
        if LineStaging.FindSet(true) then
            repeat
                NextLineNo += 10000;
                PurchaseLine.Init();
                PurchaseLine."Document Type" := PurchaseHeader."Document Type";
                PurchaseLine."Document No." := PurchaseHeader."No.";
                PurchaseLine."Line No." := NextLineNo;
                PurchaseLine.Insert(true);
                PurchaseLine.Validate(Type, PurchaseLine.Type::Item);
                PurchaseLine.Validate("No.", LineStaging."I2I Item No.");
                PurchaseLine.Validate("Location Code", LineStaging."I2I Location Code");
                PurchaseLine.Validate("Unit of Measure Code", LineStaging."I2I Unit of Measure Code");
                PurchaseLine.Validate(Quantity, LineStaging."I2I Quantity");

                if PurchaseLine."Direct Unit Cost" = 0 then
                    Error('No direct unit cost could be derived for item %1, vendor %2, and unit of measure %3. Configure the agreed purchase cost in Business Central, then reset and reprocess the staging entry.', LineStaging."I2I Item No.", HeaderStaging."I2I Vendor No.", LineStaging."I2I Unit of Measure Code");

                PurchaseLine.Modify(true);
                LineStaging."I2I Direct Unit Cost Excl. VAT" := PurchaseLine."Direct Unit Cost";
                LineStaging.Modify(true);
            until LineStaging.Next() = 0;

        HeaderStaging."I2I Target Purchase Order No." := PurchaseHeader."No.";
        HeaderStaging.Modify(true);

    end;

    [TryFunction]
    local procedure TryReleasePurchaseOrder(HeaderStaging: Record "UFC PO Header Staging")
    var
        PurchaseHeader: Record "Purchase Header";
        ReleasePurchaseDocument: Codeunit "Release Purchase Document";
    begin
        PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, HeaderStaging."I2I Target Purchase Order No.");
        ReleasePurchaseDocument.PerformManualRelease(PurchaseHeader);
    end;

    [TryFunction]
    local procedure TryPreviewReceipt(HeaderStaging: Record "UFC PO Header Staging")
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        GetReceiveOnlyPurchaseOrder(HeaderStaging, PurchaseHeader);
        PreviewReceipt(PurchaseHeader);
    end;

    [TryFunction]
    local procedure TryPostReceipt(HeaderStaging: Record "UFC PO Header Staging")
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        GetReceiveOnlyPurchaseOrder(HeaderStaging, PurchaseHeader);
        PostReceipt(PurchaseHeader);
    end;

    local procedure GetReceiveOnlyPurchaseOrder(HeaderStaging: Record "UFC PO Header Staging"; var PurchaseHeader: Record "Purchase Header")
    begin
        PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, HeaderStaging."I2I Target Purchase Order No.");
        PurchaseHeader.Receive := true;
        PurchaseHeader.Invoice := false;
    end;

    local procedure PreviewReceipt(var PurchaseHeader: Record "Purchase Header")
    var
        PurchPost: Codeunit "Purch.-Post";
    begin
        PurchPost.SetPreviewMode(true);
        if not PurchPost.Run(PurchaseHeader) then
            Error(GetLastErrorText());
    end;

    local procedure PostReceipt(var PurchaseHeader: Record "Purchase Header")
    var
        PurchPost: Codeunit "Purch.-Post";
    begin
        if not PurchPost.Run(PurchaseHeader) then
            Error(GetLastErrorText());
    end;

    local procedure IsPreviewModeCompletion(ErrorText: Text): Boolean
    var
        LowerErrorText: Text;
    begin
        LowerErrorText := LowerCase(ErrorText);
        exit(
            (StrPos(LowerErrorText, 'preview mode') > 0) or
            (StrPos(LowerErrorText, 'transaction is stopped') > 0));
    end;

}
