page 50116 "UFC PO Control Center"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Staging';
    PageType = Card;
    UsageCategory = None;

    layout
    {
        area(content)
        {
            usercontrol(OperationsDesk; "UFC PO Operations Dashboard")
            {
                ApplicationArea = All;

                trigger AddInReady()
                begin
                    LoadDashboard();
                end;

                trigger RefreshDashboard()
                begin
                    LoadDashboard();
                end;

                trigger ProcessReady()
                begin
                    ProcessingMgt.ProcessOpenEntries();
                    LoadDashboard();
                end;

                trigger ProcessSelected(SelectedEntryNosJson: Text)
                var
                    ProcessedCount: Integer;
                begin
                    ProcessedCount := ProcessingMgt.ProcessSelectedEntryNos(SelectedEntryNosJson);
                    if ProcessedCount > 0 then
                        Message(SelectedProcessedMsg, ProcessedCount)
                    else
                        Message(NoOpenSelectionMsg);
                    LoadDashboard();
                end;

                trigger ResetFailed()
                var
                    ResetCount: Integer;
                begin
                    ResetCount := ProcessingMgt.FailedEntryCount();
                    if ResetCount = 0 then begin
                        LoadDashboard();
                        exit;
                    end;

                    if not Confirm(ResetFailedQst, false, ResetCount) then
                        exit;

                    ResetCount := ProcessingMgt.ResetFailedEntries();
                    if ResetCount > 0 then
                        Message(ResetCompletedMsg, ResetCount);
                    LoadDashboard();
                end;

                trigger ReviewErrors()
                var
                    ErrorLog: Record "UFC PO Error Log";
                begin
                    Page.Run(Page::"UFC PO Error Log", ErrorLog);
                    LoadDashboard();
                end;

                trigger OpenStaging()
                var
                    HeaderStaging: Record "UFC PO Header Staging";
                begin
                    Page.Run(Page::"UFC PO Staging List", HeaderStaging);
                    LoadDashboard();
                end;

                trigger OpenEntry(EntryNo: Integer)
                var
                    HeaderStaging: Record "UFC PO Header Staging";
                begin
                    if HeaderStaging.Get(EntryNo) then
                        Page.Run(Page::"UFC PO Staging Card", HeaderStaging);
                    LoadDashboard();
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshDashboard)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    LoadDashboard();
                end;
            }
        }
    }

    local procedure LoadDashboard()
    var
        HeaderStaging: Record "UFC PO Header Staging";
        ErrorLog: Record "UFC PO Error Log";
        Setup: Record "UFC SI Integration Setup";
        Model: JsonObject;
        Entries: JsonArray;
        Entry: JsonObject;
        DashboardText: Text;
        EntryCount: Integer;
    begin
        Model.Add('title', 'Purchase Order Staging');
        Model.Add('subtitle', 'UFC integration workspace — i6 EOD push to Business Central');
        Model.Add('documentName', 'purchase order');
        Model.Add('documentPlural', 'purchase orders');
        Model.Add('documentNoLabel', 'Purchase Order No.');
        Model.Add('partnerLabel', 'Vendor');
        Model.Add('detailLabel', 'Document Date');
        Model.Add('createdLabel', 'Created');
        Model.Add('createdNote', 'Purchase orders created in BC');
        Model.Add('readyDescription', 'validated staging records ready for purchase order creation');
        Model.Add('ready', CountByStatus(Enum::"UFC PO Integration Status"::Open));
        Model.Add('failed', CountByStatus(Enum::"UFC PO Integration Status"::Failed));
        Model.Add('processing', CountByStatus(Enum::"UFC PO Integration Status"::Processing));
        Model.Add('success', CountByStatus(Enum::"UFC PO Integration Status"::Success));
        Model.Add('total', HeaderStaging.Count());
        Model.Add('errorLogCount', ErrorLog.Count());
        ErrorLog.SetRange("I2I Header Entry No.", 0);
        Model.Add('preStagingErrorCount', ErrorLog.Count());

        if Setup.Get('SETUP') then begin
            Model.Add('inboundEnabled', Setup."I2I PO Inbound Service Enabled");
            if Setup."I2I Last PO Receipt At" <> 0DT then
                Model.Add('lastActivity', Format(Setup."I2I Last PO Receipt At"))
            else
                Model.Add('lastActivity', 'No i6 purchase receipt or test upload has been completed.');
        end else begin
            Model.Add('inboundEnabled', false);
            Model.Add('lastActivity', 'Integration setup has not been created.');
        end;        HeaderStaging.SetCurrentKey("I2I Received At");
        HeaderStaging.Ascending(false);
        if HeaderStaging.FindSet() then
            repeat
                Clear(Entry);
                Entry.Add('entryNo', HeaderStaging."I2I Entry No.");
                Entry.Add('documentId', HeaderStaging."I2I I6 Order Number");
                Entry.Add('partnerNo', HeaderStaging."I2I Vendor No.");
                Entry.Add('detail', Format(HeaderStaging."I2I Document Date"));
                Entry.Add('status', Format(HeaderStaging."I2I Integration Status"));
                Entry.Add('receivedAt', Format(HeaderStaging."I2I Received At"));
                Entries.Add(Entry);
                EntryCount += 1;
            until (HeaderStaging.Next() = 0) or (EntryCount = 50);

        Model.Add('entries', Entries);
        Model.WriteTo(DashboardText);
        CurrPage.OperationsDesk.RenderDashboard(DashboardText);
    end;

    local procedure CountByStatus(Status: Enum "UFC PO Integration Status"): Integer
    var
        HeaderStaging: Record "UFC PO Header Staging";
    begin
        HeaderStaging.SetRange("I2I Integration Status", Status);
        exit(HeaderStaging.Count());
    end;

    var
        ProcessingMgt: Codeunit "UFC PO Processing Mgt";
        ResetFailedQst: Label 'Reset %1 failed purchase order staging records to Open? Correct the issue first, then select Process Ready.';
        ResetCompletedMsg: Label '%1 failed purchase order staging records were reset to Open and can now be processed again.';
        SelectedProcessedMsg: Label '%1 selected Purchase Order staging entries were processed. Review their status and Error Log for any failures.';
        NoOpenSelectionMsg: Label 'None of the selected Purchase Order staging entries are Open and ready to process.';
}
