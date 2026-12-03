page 50117 "UFC i6 Customer API"
{
    APIPublisher = 'intwo';
    APIGroup = 'ufc';
    APIVersion = 'v1.0';
    Caption = 'UFC i6 Customer API';
    DelayedInsert = false;
    DeleteAllowed = false;
    Editable = false;
    EntityName = 'i6Customer';
    EntitySetName = 'i6Customers';
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = Customer;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(customerNumber; Rec."No.")
                {
                    Caption = 'Customer Number';
                }
                field(customerName; Rec.Name)
                {
                    Caption = 'Customer Name';
                }
                field(airlineCode; Rec."I2I Airline Code")
                {
                    Caption = 'Customer IATA/ICAO';
                }
                field(locationCode; Rec."Salesperson Code")
                {
                    Caption = 'Location IATA/ICAO';
                }
                field(customerStatus; CustomerStatus)
                {
                    Caption = 'Customer Status';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("I2I Airline Customer", true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Rec.Blocked = Rec.Blocked::" " then
            CustomerStatus := 'Enabled'
        else
            CustomerStatus := 'Disabled';
    end;

    var
        CustomerStatus: Text[10];
}
