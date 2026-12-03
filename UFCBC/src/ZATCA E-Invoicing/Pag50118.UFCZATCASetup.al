page 50118 "UFC ZATCA Setup"
{
    ApplicationArea = All;
    Caption = 'ZATCA Integration Setup';
    PageType = Card;
    SourceTable = "UFC ZATCA Setup";
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether users can submit ZATCA entries from Business Central.';
                }
                field(Environment; Rec.Environment)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the UAT or production endpoint is used.';
                }
                field("Automatic Response Polling"; Rec."Automatic Response Polling")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the scheduled queue-polling process is enabled. The job queue can be configured after UAT authentication is confirmed.';
                }
            }
            group(Connection)
            {
                Caption = 'Connection';

                field("API Base URL"; Rec."API Base URL")
                {
                    ApplicationArea = All;
                }
                field("Token Endpoint"; Rec."Token Endpoint")
                {
                    ApplicationArea = All;
                }
                field("API Version"; Rec."API Version")
                {
                    ApplicationArea = All;
                }
            }
            group(Authentication)
            {
                Caption = 'Authentication';

                field("Authentication Type"; Rec."Authentication Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Select OAuth client credentials (Basic) for the credentials supplied by Infinite.';
                }
                field("Client ID"; Rec."Client ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the User value supplied by Infinite. It is sent as the client ID in the HTTP Basic authorization header.';
                }
                field(AuthenticationSecret; AuthenticationSecret)
                {
                    ApplicationArea = All;
                    Caption = 'Authentication Secret';
                    ExtendedDatatype = Masked;
                    ToolTip = 'Stores the password or client secret in Business Central isolated storage. It is not stored in the setup table.';

                    trigger OnValidate()
                    begin
                        if AuthenticationSecret = '' then
                            exit;
                        SecretMgt.SetAuthenticationSecret(AuthenticationSecret);
                        Rec."Secret Configured" := true;
                        Rec.Modify(true);
                        Clear(AuthenticationSecret);
                        CurrPage.Update(false);
                    end;
                }
                field("Secret Configured"; Rec."Secret Configured")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
            group(SellerPayloadDetails)
            {
                Caption = 'Seller Payload Details';

                field("Seller Building No."; Rec."Seller Building No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the seller building number required in the vendor JSON payload. Company name, VAT registration number, street, city, postal code, and country are read from Company Information.';
                }
                field("Seller District"; Rec."Seller District")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the seller city subdivision or district required in the vendor JSON payload.';
                }
            }
            group(LastConnectionTest)
            {
                Caption = 'Last Connection Test';

                field("Last Test At"; Rec."Last Test At")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Last Test Message"; Rec."Last Test Message")
                {
                    ApplicationArea = All;
                    Editable = false;
                    MultiLine = true;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestConnection)
            {
                ApplicationArea = All;
                Caption = 'Test Connection';
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ResultMessage: Text;
                begin
                    if ApiMgt.TestAuthentication(ResultMessage) then
                        Message(ResultMessage)
                    else
                        Error(ResultMessage);
                end;
            }
            action(ClearAuthenticationSecret)
            {
                ApplicationArea = All;
                Caption = 'Clear Authentication Secret';
                Image = Delete;

                trigger OnAction()
                begin
                    if not Confirm(ClearSecretQst, false) then
                        exit;
                    SecretMgt.DeleteAuthenticationSecret();
                    Rec."Secret Configured" := false;
                    Rec.Modify(true);
                    CurrPage.Update(false);
                end;
            }
            action(OpenZatcaEntries)
            {
                ApplicationArea = All;
                Caption = 'ZATCA Entries';
                Image = List;
                RunObject = page "UFC ZATCA Entries";
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get('SETUP') then begin
            Rec.Init();
            Rec."Primary Key" := 'SETUP';
            Rec.Insert(true);
        end;
        RefreshSecretStatus();
    end;

    local procedure RefreshSecretStatus()
    begin
        if Rec."Secret Configured" = SecretMgt.HasAuthenticationSecret() then
            exit;
        Rec."Secret Configured" := SecretMgt.HasAuthenticationSecret();
        Rec.Modify(true);
    end;

    var
        ApiMgt: Codeunit "UFC ZATCA API Mgt";
        SecretMgt: Codeunit "UFC ZATCA Secret Mgt";
        AuthenticationSecret: Text[250];
        ClearSecretQst: Label 'Clear the ZATCA authentication secret from isolated storage?';
}
