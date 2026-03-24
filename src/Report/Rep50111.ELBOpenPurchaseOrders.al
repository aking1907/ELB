report 50111 "ELB Open Purchase Orders"
{
    ApplicationArea = All;
    Caption = 'ELB Open Purchase Orders';
    DefaultLayout = RDLC;
    RDLCLayout = './src/Report/RDLC/Rep50111.ELBOpenPurchaseOrders.rdlc';

    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(Header; "Purchase Header")
        {
            DataItemTableView = where("Document Type" = const(Order));
            column(BuyfromVendorNo; "Buy-from Vendor No.") { }
            column(BuyfromVendorName; "Buy-from Vendor Name") { }
            column(No; "No.") { }
            column(DocumentDate; format("Document Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(CurrencyCode; "Currency Code") { }
            column(Amount; Amount) { }
            column(AmountIncludingVAT; "Amount Including VAT") { }
            column(ReceivedTotal; ReceivedTotal) { }
            column(UnreceivedTotal; UnreceivedTotal) { }
            column(TodayDate; format(Today(), 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(CompanyName; CompanyInformation.Name) { }
            column(CompanyAddress; CompanyInformation.Address) { }
            column(CompanyAddress2; CompanyInformation.City + ' ' + CompanyInformation.County + ', ' + CompanyInformation."Post Code") { }
            column(YourReference; "Your Reference") { }
            column(ExpectedReceiptDate; format("Expected Receipt Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            dataitem(Line; "Purchase Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Header;
                DataItemTableView = sorting("Document No.", "Line No.");
                column(ItemNo; "No.") { }
                column(Description; Description) { }
                column(ItemReferenceNo; "Item Reference No.") { }
                column(Quantity; Quantity) { }
                column(UnitOfMeasure; "Unit of Measure Code") { }
                column(UnitCost; "Unit Cost") { }
                column(LineAmount; "Amount Including VAT") { }
                column(QtyReceived; Line."Quantity Received") { }
                column(ItemGTIN; ItemGTIN) { }
                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                begin
                    ItemGTIN := '';
                    if Line.Quantity <> 0 then begin
                        ReceivedTotal += Line."Amount Including VAT" * Line."Quantity Received" / Line.Quantity;
                        UnreceivedTotal += Line."Amount Including VAT" - Line."Amount Including VAT" * Line."Quantity Received" / Line.Quantity;
                    end;

                    if (Line.Type = Line.Type::Item) and Item.Get(Line."No.") then
                        ItemGTIN := Item.GTIN;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                ReceivedTotal := 0;
                UnreceivedTotal := 0;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    var
        CompanyInformation: Record "Company Information";
        ReceivedTotal: Decimal;
        UnreceivedTotal: Decimal;
        ItemGTIN: Text[50];

    trigger OnPreReport()
    begin
        CompanyInformation.Get();
    end;
}
