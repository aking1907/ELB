report 50103 "ELB Sales Invoice"
{
    ApplicationArea = All;
    Caption = 'ELB Sales Invoice';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/Report/RDLC/Rep50103.ELBSalesInvoice.rdlc';

    dataset
    {
        dataitem(Header; "Sales Invoice Header")
        {
            RequestFilterFields = "No.";

            column(No; "No.") { }
            column(BilltoCustomerNo; "Bill-to Customer No.") { }
            column(QuoteNo; "Quote No.") { }
            column(CustAddr1; CustAddr[1]) { }
            column(CustAddr2; CustAddr[2]) { }
            column(CustAddr3; CustAddr[3]) { }
            column(CustAddr4; CustAddr[4]) { }
            column(CustAddr5; CustAddr[5]) { }
            column(CustAddr6; CustAddr[6]) { }
            column(ShipToAddr1; ShipToAddr[1]) { }
            column(ShipToAddr2; ShipToAddr[2]) { }
            column(ShipToAddr3; ShipToAddr[3]) { }
            column(ShipToAddr4; ShipToAddr[4]) { }
            column(ShipToAddr5; ShipToAddr[5]) { }
            column(ShipToAddr6; ShipToAddr[6]) { }
            column(PostingDate; Format("Posting Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(OrderDate; Format("Order Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(ShippingAgent; "Shipping Agent Code") { }
            column(ShipmentMethodCode; "Shipment Method Code") { }
            column(PaymentTermsCode; GetPaymentTermsDesc("Payment Terms Code")) { }
            column(ShipmentDate; Format("Shipment Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(SalespersonCode; GetSalespersonName("Salesperson Code")) { }
            column(ExternalDocumentNo; "External Document No.") { }
            column(ShowShippingAddr; ShowShippingAddr) { }
            column(HomePage; GetHomePage("Sell-to Customer No.")) { }
            column(CompanyName; UpperCase(CompanyInformation.Name)) { }
            column(CompanyAddress; UpperCase(CompanyInformation.Address)) { }
            column(CompanyAddress2; UpperCase(CompanyInformation.City + ' ' + CompanyInformation.County + ', ' + CompanyInformation."Post Code")) { }
            column(CompanyPhone; UpperCase('PHONE: ' + CompanyInformation."Phone No.")) { }
            column(CompanyFax; UpperCase('FAX: ' + CompanyInformation."Fax No.")) { }
            column(CompanyLogo; CompanyInformation.Picture) { }
            column(OrderNo; "Order No.") { }
            column(TotalPieces; TotalPieces) { }
            column(TotalPrice; TotalPrice) { }

            dataitem(Line; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Header;
                UseTemporary = true;

                column(ItemNo; "No.") { }
                column(Description; Description) { }
                column(ItemReferenceNo; "Item Reference No.") { }
                column(Quantity; Quantity) { }
                column(UnitOfMeasure; "Unit of Measure") { }
                column(UnitCost; "Unit Cost") { }
                column(UnitPrice; "Unit Price") { }
                column(RetailPrice; "ELB Retail Price") { }
                column(Amount; Amount) { }
            }

            trigger OnAfterGetRecord()
            var
                Customer: Record Customer;
                SalesInvoiceLine: Record "Sales Invoice Line";
                FormatAddr: Codeunit "Format Address";
                i: Integer;
                Skip: Boolean;
            begin
                FormatAddr.SalesInvBillTo(CustAddr, Header);
                Skip := false;
                if Customer.Get(Header."Bill-to Customer No.") then
                    for i := 1 to 8 do begin
                        if not Skip and (CustAddr[i] = '') then begin
                            CustAddr[i] := 'Phone: ' + Customer."Phone No.";
                            Skip := true;
                        end;
                    end;

                FormatAddr.SalesInvShipTo(ShipToAddr, CustAddr, Header);
                Skip := false;
                if Customer.Get(Header."Bill-to Customer No.") then
                    for i := 1 to 8 do begin
                        if not Skip and (ShipToAddr[i] = '') then begin
                            ShipToAddr[i] := 'Phone: ' + Customer."Phone No.";
                            Skip := true;
                        end;
                    end;

                i := 0;
                TotalPieces := 0;
                TotalPrice := 0;

                SalesInvoiceLine.SetCurrentKey(Description, "No.");
                SalesInvoiceLine.SetRange("Document No.", Header."No.");
                SalesInvoiceLine.SetFilter(Quantity, '<>0');
                SalesInvoiceLine.FindSet();
                repeat
                    Skip := false;
                    TotalPieces += SalesInvoiceLine.Quantity;
                    TotalPrice += SalesInvoiceLine.Amount;

                    if Consolidate then begin
                        Line.Reset();
                        Line.SetRange(Type, SalesInvoiceLine.Type);
                        Line.SetRange("No.", SalesInvoiceLine."No.");
                        Line.SetRange("Unit of Measure Code", SalesInvoiceLine."Unit of Measure Code");
                        Line.SetRange("Unit Price", SalesInvoiceLine."Unit Price");
                        if Line.FindFirst() then begin
                            Skip := true;
                            Line.Quantity += SalesInvoiceLine.Quantity;
                            Line.Amount := SalesInvoiceLine.Amount;
                            Line.Modify();
                        end;
                    end;

                    if not Skip then begin
                        i += 1;
                        Line := SalesInvoiceLine;
                        Line."Line No." := i;
                        Line.Insert();
                    end;
                until SalesInvoiceLine.Next() = 0;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                // field(NumberOfCopies; NumberOfCopies)
                // {
                //     ApplicationArea = All;
                //     Caption = 'Number Of Copies';
                //     ToolTip = 'Specifies the Number Of Copies field.';
                // }
                field(Consolidate; Consolidate)
                {
                    ApplicationArea = All;
                    Caption = 'Consolidate';
                    ToolTip = 'Specifies the Consolidate field.';
                }
            }
        }
    }
    trigger OnPreReport()
    begin
        NumberOfCopies := 1;
        CompanyInformation.SetAutoCalcFields(Picture);
        CompanyInformation.Get();
    end;

    local procedure GetSalespersonName(SalespersonCode: Code[20]): Text[50]
    var
        Salesperson: Record "Salesperson/Purchaser";
    begin
        if not Salesperson.Get(SalespersonCode) then
            exit('');

        exit(Salesperson.Name);
    end;

    local procedure GetPaymentTermsDesc(PaymentTermsCode: Code[20]): Text[50]
    var
        PaymentTerms: Record "Payment Terms";
    begin
        if not PaymentTerms.Get(PaymentTermsCode) then
            exit('');

        exit(CopyStr(PaymentTerms.Description, 1, 50));
    end;

    local procedure GetHomePage(CustomerCode: Code[20]): Text[80]
    var
        Customer: Record Customer;
    begin
        if not Customer.Get(CustomerCode) then
            exit('');

        exit(Customer."Home Page");
    end;

    var
        CompanyInformation: Record "Company Information";
        CustAddr: array[8] of Text[100];
        ShipToAddr: array[8] of Text[100];
        ShowShippingAddr: Boolean;
        TotalPieces: Decimal;
        TotalPrice: Decimal;
        NumberOfCopies: Integer;
        Consolidate: Boolean;
}
