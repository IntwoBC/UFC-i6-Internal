codeunit 50110 "UFC PO Processing Mgt"
{
    procedure ProcessOpenEntries()
    var
        HeaderStaging: Record "UFC PO Header Staging";
    begin
        HeaderStaging.SetRange("I2I Integration Status", Enum::"UFC PO Integration Status"::Open);
        if HeaderStaging.FindSet(false) then
            repeat
                ProcessEntry(HeaderStaging);
            until HeaderStaging.Next() = 0;
    end;

    procedure ProcessSelectedEntries(var HeaderStaging: Record "UFC PO Header Staging"): Integer
    var
        ProcessedCount: Integer;
    begin
        if HeaderStaging.FindSet(false) then
            repeat
                ProcessEntry(HeaderStaging);
                ProcessedCount += 1;
            until HeaderStaging.Next() = 0;

        exit(ProcessedCount);
    end;

    procedure ProcessSelectedEntryNos(SelectedEntryNosJson: Text): Integer
    var
        SelectedEntryNos: JsonArray;
        EntryNoToken: JsonToken;
        HeaderStaging: Record "UFC PO Header Staging";
        EntryNo: Integer;
        ProcessedCount: Integer;
    begin
        if SelectedEntryNosJson = '' then
            exit(0);

        if not SelectedEntryNos.ReadFrom(SelectedEntryNosJson) then
            Error('The selected Purchase Order staging entries could not be read. Refresh the dashboard and try again.');

        foreach EntryNoToken in SelectedEntryNos do begin
            EntryNo := EntryNoToken.AsValue().AsInteger();
            if HeaderStaging.Get(EntryNo) and
               (HeaderStaging."I2I Integration Status" = Enum::"UFC PO Integration Status"::Open) then begin
                ProcessEntry(HeaderStaging);
                ProcessedCount += 1;
            end;
        end;

        exit(ProcessedCount);
    end;

    procedure FailedEntryCount(): Integer
    var
        HeaderStaging: Record "UFC PO Header Staging";
    begin
        HeaderStaging.SetRange("I2I Integration Status", Enum::"UFC PO Integration Status"::Failed);
        exit(HeaderStaging.Count());
    end;

    procedure ResetFailedEntries(): Integer
    var
        HeaderStaging: Record "UFC PO Header Staging";
        ResetCount: Integer;
    begin
        HeaderStaging.SetRange("I2I Integration Status", Enum::"UFC PO Integration Status"::Failed);
        while HeaderStaging.FindFirst() do begin
            ResetFailedEntry(HeaderStaging);
            ResetCount += 1;
        end;

        exit(ResetCount);
    end;

    procedure ResetEntryForReprocessing(var HeaderStaging: Record "UFC PO Header Staging")
    var
        PreviousStatus: Text;
        ResetDetails: Text;
    begin
        if (HeaderStaging."I2I Integration Status" <> Enum::"UFC PO Integration Status"::Failed) and
           (HeaderStaging."I2I Integration Status" <> Enum::"UFC PO Integration Status"::Processing) then
            Error('Only failed or interrupted Processing entries can be reset for reprocessing.');

        PreviousStatus := Format(HeaderStaging."I2I Integration Status");
        ResetFailedEntry(HeaderStaging);

        ResetDetails := StrSubstNo('Entry was reset from %1 to Open for reprocessing.', PreviousStatus);
        if HeaderStaging."I2I Target Purchase Order No." <> '' then
            ResetDetails += StrSubstNo(' Linked purchase order %1 was not changed.', HeaderStaging."I2I Target Purchase Order No.");
        TimelineMgt.LogStep(HeaderStaging, 'Manual reset', Enum::"UFC PO Timeline Outcome"::Success, ResetDetails);
    end;

    procedure ProcessEntry(var HeaderStaging: Record "UFC PO Header Staging")
    var
        ErrorText: Text;
        CleanupDetails: Text;
        PurchaseOrderNo: Code[20];
    begin
        if HeaderStaging."I2I Integration Status" <> Enum::"UFC PO Integration Status"::Open then
            exit;

        TimelineMgt.LogStep(HeaderStaging, 'Reference data validation', Enum::"UFC PO Timeline Outcome"::Started, 'Checking vendor, item, location, unit of measure, duplicate order, and staged lines.');
        if not ValidateReferenceData(HeaderStaging, ErrorText) then begin
            TimelineMgt.LogStep(HeaderStaging, 'Reference data validation', Enum::"UFC PO Timeline Outcome"::Error, ErrorText);
            MarkFailed(HeaderStaging, ErrorText);
            exit;
        end;
        TimelineMgt.LogStep(HeaderStaging, 'Reference data validation', Enum::"UFC PO Timeline Outcome"::Success, 'All prerequisite master data and staging checks passed.');

        HeaderStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Processing;
        HeaderStaging."I2I Error Message" := '';
        HeaderStaging.Modify(true);
        TimelineMgt.LogStep(HeaderStaging, 'Purchase order creation', Enum::"UFC PO Timeline Outcome"::Started, 'Creating the purchase order and its lines.');

        if not PurchaseOrderMgt.CreatePurchaseOrder(HeaderStaging, ErrorText) then begin
            HeaderStaging.Get(HeaderStaging."I2I Entry No.");
            PurchaseOrderMgt.CleanupFailedPurchaseOrder(HeaderStaging, CleanupDetails);
            ErrorText := StrSubstNo('Purchase order creation failed. Details: %1 Cleanup: %2', ErrorText, CleanupDetails);
            TimelineMgt.LogStep(HeaderStaging, 'Purchase order creation', Enum::"UFC PO Timeline Outcome"::Error, ErrorText);
            MarkFailed(HeaderStaging, ErrorText);
            exit;
        end;

        HeaderStaging.Get(HeaderStaging."I2I Entry No.");
        PurchaseOrderNo := HeaderStaging."I2I Target Purchase Order No.";
        TimelineMgt.LogStep(HeaderStaging, 'Purchase order creation', Enum::"UFC PO Timeline Outcome"::Success, StrSubstNo('Purchase order %1 and its lines were created successfully.', PurchaseOrderNo));

        TimelineMgt.LogStep(HeaderStaging, 'Purchase order release', Enum::"UFC PO Timeline Outcome"::Started, StrSubstNo('Releasing purchase order %1.', PurchaseOrderNo));
        if not PurchaseOrderMgt.ReleasePurchaseOrder(HeaderStaging, ErrorText) then begin
            HeaderStaging.Get(HeaderStaging."I2I Entry No.");
            PurchaseOrderMgt.CleanupFailedPurchaseOrder(HeaderStaging, CleanupDetails);
            ErrorText := StrSubstNo('Purchase order %1 was created, but release failed. Details: %2 Cleanup: %3', PurchaseOrderNo, ErrorText, CleanupDetails);
            TimelineMgt.LogStep(HeaderStaging, 'Purchase order release', Enum::"UFC PO Timeline Outcome"::Error, ErrorText);
            MarkFailed(HeaderStaging, ErrorText);
            exit;
        end;
        TimelineMgt.LogStep(HeaderStaging, 'Purchase order release', Enum::"UFC PO Timeline Outcome"::Success, StrSubstNo('Purchase order %1 was released successfully.', PurchaseOrderNo));

        TimelineMgt.LogStep(HeaderStaging, 'Receipt preview', Enum::"UFC PO Timeline Outcome"::Started, StrSubstNo('Validating receipt posting for purchase order %1 in preview mode.', PurchaseOrderNo));
        if not PurchaseOrderMgt.PreviewPurchaseReceipt(HeaderStaging, ErrorText) then begin
            HeaderStaging.Get(HeaderStaging."I2I Entry No.");
            PurchaseOrderMgt.CleanupFailedPurchaseOrder(HeaderStaging, CleanupDetails);
            ErrorText := StrSubstNo('Purchase order %1 was created and released successfully, but receipt preview failed. Details: %2 Cleanup: %3', PurchaseOrderNo, ErrorText, CleanupDetails);
            TimelineMgt.LogStep(HeaderStaging, 'Receipt preview', Enum::"UFC PO Timeline Outcome"::Error, ErrorText);
            MarkFailed(HeaderStaging, ErrorText);
            exit;
        end;
        TimelineMgt.LogStep(HeaderStaging, 'Receipt preview', Enum::"UFC PO Timeline Outcome"::Success, StrSubstNo('Receipt preview completed successfully for purchase order %1.', PurchaseOrderNo));

        TimelineMgt.LogStep(HeaderStaging, 'Receipt posting', Enum::"UFC PO Timeline Outcome"::Started, StrSubstNo('Posting receipt only for purchase order %1; no purchase invoice will be created.', PurchaseOrderNo));
        if not PurchaseOrderMgt.PostPurchaseReceipt(HeaderStaging, ErrorText) then begin
            HeaderStaging.Get(HeaderStaging."I2I Entry No.");
            PurchaseOrderMgt.CleanupFailedPurchaseOrder(HeaderStaging, CleanupDetails);
            ErrorText := StrSubstNo('Purchase order %1 was created and released, and receipt preview succeeded, but receipt posting failed. Details: %2 Cleanup: %3', PurchaseOrderNo, ErrorText, CleanupDetails);
            TimelineMgt.LogStep(HeaderStaging, 'Receipt posting', Enum::"UFC PO Timeline Outcome"::Error, ErrorText);
            MarkFailed(HeaderStaging, ErrorText);
            exit;
        end;
        TimelineMgt.LogStep(HeaderStaging, 'Receipt posting', Enum::"UFC PO Timeline Outcome"::Success, StrSubstNo('Purchase receipt was posted successfully for purchase order %1. No purchase invoice was created.', PurchaseOrderNo));

        HeaderStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Success;
        HeaderStaging."I2I Error Message" := '';
        HeaderStaging."I2I Processed At" := CurrentDateTime();
        HeaderStaging.Modify(true);
        MarkLinesSuccessful(HeaderStaging."I2I Entry No.");
    end;

    local procedure ValidateReferenceData(var HeaderStaging: Record "UFC PO Header Staging"; var ErrorText: Text): Boolean
    var
        Vendor: Record Vendor;
        Item: Record Item;
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        Location: Record Location;
        LineStaging: Record "UFC PO Line Staging";
        PurchaseHeader: Record "Purchase Header";
        ExistingPurchaseLine: Record "Purchase Line";
    begin
        Clear(ErrorText);

        if not Vendor.Get(HeaderStaging."I2I Vendor No.") then begin
            ErrorText := StrSubstNo('Vendor %1 does not exist in Business Central.', HeaderStaging."I2I Vendor No.");
            exit(false);
        end;

        if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, HeaderStaging."I2I I6 Order Number") then begin
            ExistingPurchaseLine.SetRange("Document Type", ExistingPurchaseLine."Document Type"::Order);
            ExistingPurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
            ExistingPurchaseLine.SetFilter("Quantity Received", '<>%1', 0);
            if ExistingPurchaseLine.FindFirst() then
                ErrorText := StrSubstNo('Purchase order %1 already exists and line %2 has received quantity %3 (Qty. Rcd. Not Invoiced: %4). Review or undo the posted receipt before resetting and reprocessing this staging entry.', PurchaseHeader."No.", ExistingPurchaseLine."Line No.", ExistingPurchaseLine."Quantity Received", ExistingPurchaseLine."Qty. Rcd. Not Invoiced")
            else
                ErrorText := StrSubstNo('A Business Central purchase order already exists for i6 order %1.', HeaderStaging."I2I I6 Order Number");
            exit(false);
        end;

        LineStaging.SetRange("I2I Header Entry No.", HeaderStaging."I2I Entry No.");
        if not LineStaging.FindSet() then begin
            ErrorText := 'No line staging records exist for the purchase order header.';
            exit(false);
        end;

        repeat
            if not Item.Get(LineStaging."I2I Item No.") then begin
                ErrorText := StrSubstNo('Line %1: item %2 does not exist in Business Central.', LineStaging."I2I I6 Line No.", LineStaging."I2I Item No.");
                exit(false);
            end;

            if not Location.Get(LineStaging."I2I Location Code") then begin
                ErrorText := StrSubstNo('Line %1: location %2 does not exist in Business Central.', LineStaging."I2I I6 Line No.", LineStaging."I2I Location Code");
                exit(false);
            end;

            if (Item."Base Unit of Measure" <> LineStaging."I2I Unit of Measure Code") and
               (not ItemUnitOfMeasure.Get(LineStaging."I2I Item No.", LineStaging."I2I Unit of Measure Code")) then begin
                ErrorText := StrSubstNo('Line %1: unit of measure %2 is not configured for item %3.', LineStaging."I2I I6 Line No.", LineStaging."I2I Unit of Measure Code", LineStaging."I2I Item No.");
                exit(false);
            end;
        until LineStaging.Next() = 0;

        exit(true);
    end;

    local procedure MarkFailed(var HeaderStaging: Record "UFC PO Header Staging"; ErrorText: Text)
    var
        LineStaging: Record "UFC PO Line Staging";
    begin
        HeaderStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Failed;
        HeaderStaging."I2I Error Message" := CopyStr(ErrorText, 1, MaxStrLen(HeaderStaging."I2I Error Message"));
        HeaderStaging."I2I Processed At" := CurrentDateTime();
        HeaderStaging.Modify(true);

        LineStaging.SetRange("I2I Header Entry No.", HeaderStaging."I2I Entry No.");
        if LineStaging.FindSet(true) then
            repeat
                LineStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Failed;
                LineStaging."I2I Error Message" := CopyStr(ErrorText, 1, MaxStrLen(LineStaging."I2I Error Message"));
                LineStaging.Modify(true);
            until LineStaging.Next() = 0;

        ErrorMgt.LogError(Enum::"UFC PO Error Stage"::Processing, HeaderStaging."I2I I6 Order Number", HeaderStaging."I2I Entry No.", HeaderStaging."I2I Correlation ID", ErrorText);
    end;

    local procedure ResetFailedEntry(var HeaderStaging: Record "UFC PO Header Staging")
    var
        LineStaging: Record "UFC PO Line Staging";
    begin
        HeaderStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
        HeaderStaging."I2I Error Message" := '';
        HeaderStaging."I2I Processed At" := 0DT;
        HeaderStaging.Modify(true);

        LineStaging.SetRange("I2I Header Entry No.", HeaderStaging."I2I Entry No.");
        if LineStaging.FindSet(true) then
            repeat
                LineStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Open;
                LineStaging."I2I Error Message" := '';
                LineStaging.Modify(true);
            until LineStaging.Next() = 0;
    end;

    local procedure MarkLinesSuccessful(HeaderEntryNo: Integer)
    var
        LineStaging: Record "UFC PO Line Staging";
    begin
        LineStaging.SetRange("I2I Header Entry No.", HeaderEntryNo);
        if LineStaging.FindSet(true) then
            repeat
                LineStaging."I2I Integration Status" := Enum::"UFC PO Integration Status"::Success;
                LineStaging."I2I Error Message" := '';
                LineStaging.Modify(true);
            until LineStaging.Next() = 0;
    end;

    var
        ErrorMgt: Codeunit "UFC PO Error Mgt";
        TimelineMgt: Codeunit "UFC PO Timeline Mgt";
        PurchaseOrderMgt: Codeunit "UFC PO Create Order";
}
