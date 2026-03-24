report 50102 "ELB SO Confirmation"
{
    ApplicationArea = All;
    Caption = 'ELB Sales Order Confirmation';
    UsageCategory = ReportsAndAnalysis;
    // DefaultLayout = RDLC;
    // RDLCLayout = './src/Report/RDLC/Rep50102.ELBSOConfirmation.rdlc';
    DefaultRenderingLayout = DefaultLayout;

    dataset
    {
        dataitem(Header; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(No; "No.") { }
            column(SelltoCustomerNo; "Sell-to Customer No.") { }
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
            column(IsVOCState; IsVOCState()) { }
            column(OrderDate; Format("Order Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(ShipmentMethodCode; "Shipment Method Code") { }
            column(PaymentTermsCode; GetPaymentTermsDesc("Payment Terms Code")) { }
            column(ShipmentDate; Format("Requested Delivery Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(SalespersonCode; GetSalespersonName("Salesperson Code")) { }
            column(ExternalDocumentNo; "External Document No.") { }
            column(CompanyName; CompanyInformation.Name) { }
            column(CompanyAddress; CompanyInformation.Address) { }
            column(CompanyAddress2; CompanyInformation.City + ' ' + CompanyInformation.County + ', ' + CompanyInformation."Post Code") { }
            column(ShowShippingAddr; ShowShippingAddr) { }
            column(TotalPieces; format(TotalPieces)) { }
            column(TotalPrice; TotalPrice) { }
            column(HomePage; GetHomePage("Sell-to Customer No.")) { }
            column(WorkDescription; GetWorkDescription()) { }

            dataitem(Line; "Sales Line")
            {
                UseTemporary = true;
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Header;
                DataItemTableView = sorting("Document No.", "Line No.");
                column(ItemNo; "No.") { }
                column(Description; Description) { }
                column(ItemReferenceNo; "Item Reference No.") { }
                column(Quantity; Quantity) { }
                column(UnitOfMeasure; "Unit of Measure Code") { }
                column(ELBConvertUOM; ELBConvertUOM) { }
                column(ELBConvertQuantity; format(Round(ELBConvertQuantity, 0.01), 0, '<Sign><Integer><Decimals>')) { }
                column(QtyPerConvertedUoM; QtyPerConvertedUoM) { }
                column(UnitCost; "Unit Cost") { }
                column(UnitPrice; "Unit Price") { }
                column(RetailPrice; "ELB Retail Price") { }
                column(Amount; Amount) { }
                column(QtyPerUoM; "Qty. per Unit of Measure") { }

                trigger OnAfterGetRecord()
                var
                    Customer: Record Customer;
                    ItemUoM: Record "Item Unit of Measure";
                begin
                    ELBConvertUOM := "Unit of Measure Code";
                    ELBConvertQuantity := 0;
                    QtyPerConvertedUoM := '';

                    Customer.Get(Header."Sell-to Customer No.");
                    if Customer."ELB Convert Item UoM" <> '' then
                        if ItemUoM.Get("No.", Customer."ELB Convert Item UoM") then
                            if ItemUoM."Qty. per Unit of Measure" <> 0 then begin
                                ELBConvertUOM := Customer."ELB Convert Item UoM";
                                ELBConvertQuantity := "Quantity (Base)" / ItemUoM."Qty. per Unit of Measure";
                                QtyPerConvertedUoM := ELBConvertUOM + ' ' + format(ItemUoM."Qty. per Unit of Measure");
                            end;

                end;
            }

            trigger OnAfterGetRecord()
            var
                Customer: Record Customer;
                SalesLine: Record "Sales Line";
                WarehouseClass: Record "Warehouse Class";
                TmpWarehouseClass: Record "Warehouse Class" temporary;
                TmpSalesLine: Record "Sales Line" temporary;
                FormatAddr: Codeunit "Format Address";
                i: Integer;
                Skip: Boolean;
            begin
                FormatAddr.SalesHeaderBillTo(CustAddr, Header);
                if Customer.Get(Header."Sell-to Customer No.") then
                    for i := 1 to 8 do begin
                        if not Skip and (CustAddr[i] = '') then begin
                            CustAddr[i] := 'Phone: ' + Customer."Phone No.";
                            Skip := true;
                        end;
                    end;

                ShowShippingAddr := FormatAddr.SalesHeaderShipTo(ShipToAddr, CustAddr, Header);

                i := 0;
                TotalPieces := 0;
                TotalPrice := 0;

                // Line.Reset();
                // if not Line.IsEmpty() then
                //     CurrReport.Skip();

                SalesLine.SetRange("Document Type", Header."Document Type");
                SalesLine.SetRange("Document No.", Header."No.");
                if SalesLine.FindSet() then
                    repeat
                        TmpSalesLine := SalesLine;
                        TmpSalesLine.Insert();

                        if SalesLine."ELB Warehouse Class Code" <> '' then
                            if not TmpWarehouseClass.Get(SalesLine."ELB Warehouse Class Code") then begin
                                WarehouseClass.Get(SalesLine."ELB Warehouse Class Code");
                                TmpWarehouseClass := WarehouseClass;
                                TmpWarehouseClass.Insert();
                            end;

                    until SalesLine.Next() = 0;

                if TmpWarehouseClass.FindSet() then
                    repeat
                        if TmpWarehouseClass."ELB Sorting Type" = TmpWarehouseClass."ELB Sorting Type"::Numeric then
                            TmpSalesLine.SetCurrentKey("No.", Description)
                        else
                            if TmpWarehouseClass."ELB Sorting Type" = TmpWarehouseClass."ELB Sorting Type"::Alpha then
                                TmpSalesLine.SetCurrentKey(Description, "No.");

                        TmpSalesLine.SetRange("ELB Warehouse Class Code", TmpWarehouseClass.Code);
                        TmpSalesLine.FindSet();
                        repeat
                            Line := TmpSalesLine;
                            Line."Line No." := i;
                            Line.Insert();

                            TotalPieces += Line.Quantity;
                            TotalPrice += Line.Amount;
                            i += 1;
                        until TmpSalesLine.Next() = 0;
                    until TmpWarehouseClass.Next() = 0;

                TmpSalesLine.SetRange("ELB Warehouse Class Code", '');
                if TmpSalesLine.FindSet() then
                    repeat
                        Line := TmpSalesLine;
                        Line."Line No." := i;
                        Line.Insert();

                        TotalPieces += Line.Quantity;
                        TotalPrice += Line.Amount;
                        i += 1;
                    until TmpSalesLine.Next() = 0;
            end;
        }
    }
    rendering
    {
        layout(DefaultLayout)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50102.ELBSOConfirmation.rdlc';
            Caption = 'Order Confirmation';
            Summary = 'First custom layout summary';
        }
        layout(UOMConvertedLayout)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50102.ELBSOConfirmationConverted.rdlc';
            Caption = 'Order Confirmation Converted';
            Summary = 'First custom layout summary';
        }
    }
    trigger OnPreReport()
    begin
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

    local procedure IsVOCState(): Boolean
    var
        ELBGeneralSetup: Record "ELB General Setup";
        CustomerMgt: Codeunit "Customer Mgt.";
        ShipToOptions: Option "Default (Sell-to Address)","Alternate Shipping Address","Custom Address";
        BillToOptions: Option "Default (Customer)","Another Customer","Custom Address";
        State: Code[20];
    begin
        // State := Header."Ship-to County";
        // CustomerMgt.CalculateShipToBillToOptions(ShipToOptions, BillToOptions, Header);
        // if ShipToOptions = ShipToOptions::"Default (Sell-to Address)" then
        State := Header."Sell-to County";

        ELBGeneralSetup.Get();
        if StrPos(ELBGeneralSetup."VOC State Filter", State) > 0 then
            exit(true);

        exit(false);
    end;


    var
        CompanyInformation: Record "Company Information";
        CustAddr: array[8] of Text[100];
        ShipToAddr: array[8] of Text[100];
        ShowShippingAddr: Boolean;
        TotalPieces: Decimal;
        TotalPrice: Decimal;
        ELBConvertQuantity: Decimal;
        ELBConvertUOM: Code[10];
        QtyPerConvertedUoM: Code[10];
}
