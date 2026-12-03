table 50111 "UFC ZATCA Entry"
{
    Caption = 'UFC ZATCA E-Invoice Entry';
    DataClassification = CustomerContent;
    DrillDownPageId = "UFC ZATCA Entries";
    LookupPageId = "UFC ZATCA Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "Source Document Type"; Text[30])
        {
            Caption = 'Source Document Type';
            DataClassification = CustomerContent;
        }
        field(11; "Source Document No."; Code[35])
        {
            Caption = 'Source Document No.';
            DataClassification = CustomerContent;
        }
        field(12; "Invoice Number"; Code[35])
        {
            Caption = 'Invoice Number';
            DataClassification = CustomerContent;
        }
        field(13; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            DataClassification = CustomerContent;
            TableRelation = Customer;
        }
        field(14; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            DataClassification = CustomerContent;
        }
        field(15; "Invoice Category"; Code[3])
        {
            Caption = 'Invoice Category';
            DataClassification = CustomerContent;
        }
        field(16; "Invoice Purpose"; Code[1])
        {
            Caption = 'Invoice Purpose';
            DataClassification = CustomerContent;
        }
        field(17; "Document Amount"; Decimal)
        {
            Caption = 'Document Amount';
            DataClassification = CustomerContent;
            AutoFormatType = 1;
        }
        field(18; "VAT Amount"; Decimal)
        {
            Caption = 'VAT Amount';
            DataClassification = CustomerContent;
            AutoFormatType = 1;
        }
        field(19; "Currency Code"; Code[10])
        {
            Caption = 'Currency Code';
            DataClassification = CustomerContent;
        }
        field(20; Status; Enum "UFC ZATCA Entry Status")
        {
            Caption = 'Status';
            DataClassification = SystemMetadata;
        }
        field(21; "ZATCA Status"; Text[50])
        {
            Caption = 'ZATCA Status';
            DataClassification = CustomerContent;
        }
        field(22; "Validation Status"; Text[30])
        {
            Caption = 'Validation Status';
            DataClassification = CustomerContent;
        }
        field(23; "Client Transmission ID"; Text[100])
        {
            Caption = 'Client Transmission ID';
            DataClassification = SystemMetadata;
        }
        field(24; "Transmission ID"; Text[100])
        {
            Caption = 'Transmission ID';
            DataClassification = CustomerContent;
        }
        field(25; "Correlation ID"; Text[100])
        {
            Caption = 'Correlation ID';
            DataClassification = CustomerContent;
        }
        field(26; "Event ID"; Text[100])
        {
            Caption = 'Event ID';
            DataClassification = CustomerContent;
        }
        field(27; "Channel ID"; Text[100])
        {
            Caption = 'Channel ID';
            DataClassification = CustomerContent;
        }
        field(28; "Queue Length"; Integer)
        {
            Caption = 'Queue Length';
            DataClassification = SystemMetadata;
        }
        field(29; "Queued At"; DateTime)
        {
            Caption = 'Queued At';
            DataClassification = SystemMetadata;
        }
        field(30; "Submitted At"; DateTime)
        {
            Caption = 'Submitted At';
            DataClassification = SystemMetadata;
        }
        field(31; "Response Received At"; DateTime)
        {
            Caption = 'Response Received At';
            DataClassification = SystemMetadata;
        }
        field(32; "Response Acknowledged At"; DateTime)
        {
            Caption = 'Response Acknowledged At';
            DataClassification = SystemMetadata;
        }
        field(33; "Validation Warning Count"; Integer)
        {
            Caption = 'Validation Warning Count';
            DataClassification = SystemMetadata;
        }
        field(34; "Validation Error Count"; Integer)
        {
            Caption = 'Validation Error Count';
            DataClassification = SystemMetadata;
        }
        field(35; "External Invoice Identifier"; Text[100])
        {
            Caption = 'External Invoice Identifier';
            DataClassification = CustomerContent;
        }
        field(36; "Invoice Hash"; Text[250])
        {
            Caption = 'Invoice Hash';
            DataClassification = CustomerContent;
        }
        field(37; "Cryptographic Stamp"; Text[250])
        {
            Caption = 'Cryptographic Stamp';
            DataClassification = CustomerContent;
        }
        field(38; "Error Message"; Text[2048])
        {
            Caption = 'Error Message';
            DataClassification = CustomerContent;
        }
        field(40; "Request Payload"; Blob)
        {
            Caption = 'Request Payload';
            DataClassification = CustomerContent;
            SubType = Memo;
        }
        field(41; "Response Payload"; Blob)
        {
            Caption = 'Response Payload';
            DataClassification = CustomerContent;
            SubType = Memo;
        }
        field(42; "Signed XML"; Blob)
        {
            Caption = 'Signed XML';
            DataClassification = CustomerContent;
            SubType = Memo;
        }
        field(43; "QR Payload"; Blob)
        {
            Caption = 'QR Payload';
            DataClassification = CustomerContent;
            SubType = Memo;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Status; Status, "Submitted At")
        {
        }
        key(Correlation; "Correlation ID")
        {
        }
        key(SourceDocument; "Source Document Type", "Source Document No.")
        {
        }
        key(Queued; "Queued At")
        {
        }
    }

    procedure SetRequestPayload(PayloadText: Text)
    var
        PayloadOutStream: OutStream;
    begin
        Clear("Request Payload");
        "Request Payload".CreateOutStream(PayloadOutStream, TextEncoding::UTF8);
        PayloadOutStream.WriteText(PayloadText);
    end;

    procedure GetRequestPayload(var PayloadText: Text)
    var
        PayloadInStream: InStream;
        PayloadBigText: BigText;
    begin
        CalcFields("Request Payload");
        Clear(PayloadText);
        if not "Request Payload".HasValue() then
            exit;
        "Request Payload".CreateInStream(PayloadInStream, TextEncoding::UTF8);
        PayloadBigText.Read(PayloadInStream);
        PayloadBigText.GetSubText(PayloadText, 1);
    end;

    procedure SetResponsePayload(PayloadText: Text)
    var
        PayloadOutStream: OutStream;
    begin
        Clear("Response Payload");
        "Response Payload".CreateOutStream(PayloadOutStream, TextEncoding::UTF8);
        PayloadOutStream.WriteText(PayloadText);
    end;

    procedure GetResponsePayload(var PayloadText: Text)
    var
        PayloadInStream: InStream;
        PayloadBigText: BigText;
    begin
        CalcFields("Response Payload");
        Clear(PayloadText);
        if not "Response Payload".HasValue() then
            exit;
        "Response Payload".CreateInStream(PayloadInStream, TextEncoding::UTF8);
        PayloadBigText.Read(PayloadInStream);
        PayloadBigText.GetSubText(PayloadText, 1);
    end;

    procedure SetSignedXml(PayloadText: Text)
    var
        PayloadOutStream: OutStream;
    begin
        Clear("Signed XML");
        "Signed XML".CreateOutStream(PayloadOutStream, TextEncoding::UTF8);
        PayloadOutStream.WriteText(PayloadText);
    end;

    procedure GetSignedXml(var PayloadText: Text)
    var
        PayloadInStream: InStream;
        PayloadBigText: BigText;
    begin
        CalcFields("Signed XML");
        Clear(PayloadText);
        if not "Signed XML".HasValue() then
            exit;
        "Signed XML".CreateInStream(PayloadInStream, TextEncoding::UTF8);
        PayloadBigText.Read(PayloadInStream);
        PayloadBigText.GetSubText(PayloadText, 1);
    end;

    procedure SetQrPayload(PayloadText: Text)
    var
        PayloadOutStream: OutStream;
    begin
        Clear("QR Payload");
        "QR Payload".CreateOutStream(PayloadOutStream, TextEncoding::UTF8);
        PayloadOutStream.WriteText(PayloadText);
    end;

    procedure GetQrPayload(var PayloadText: Text)
    var
        PayloadInStream: InStream;
        PayloadBigText: BigText;
    begin
        CalcFields("QR Payload");
        Clear(PayloadText);
        if not "QR Payload".HasValue() then
            exit;
        "QR Payload".CreateInStream(PayloadInStream, TextEncoding::UTF8);
        PayloadBigText.Read(PayloadInStream);
        PayloadBigText.GetSubText(PayloadText, 1);
    end;
}
