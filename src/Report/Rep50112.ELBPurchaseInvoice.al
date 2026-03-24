report 50112 "ELB Purchase Invoice"
{
    ApplicationArea = All;
    Caption = 'ELB Purchase Invoice';
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = Default;

    dataset
    {
        dataitem(Header; "Purch. Inv. Header")
        {
            RequestFilterFields = "No.";

            column(No; "No.") { }
            column(BuyFromVendorNo; "Buy-from Vendor No.") { }
            column(QuoteNo; "Quote No.") { }
            column(VendAddr1; VendAddr[1]) { }
            column(VendAddr2; VendAddr[2]) { }
            column(VendAddr3; VendAddr[3]) { }
            column(VendAddr4; VendAddr[4]) { }
            column(VendAddr5; VendAddr[5]) { }
            column(VendAddr6; VendAddr[6]) { }
            column(ShipToAddr1; ShipToAddr[1]) { }
            column(ShipToAddr2; ShipToAddr[2]) { }
            column(ShipToAddr3; ShipToAddr[3]) { }
            column(ShipToAddr4; ShipToAddr[4]) { }
            column(ShipToAddr5; ShipToAddr[5]) { }
            column(ShipToAddr6; ShipToAddr[6]) { }
            column(PostingDate; Format("Posting Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(OrderDate; Format("Order Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(ShipmentMethodCode; "Shipment Method Code") { }
            column(PaymentTermsCode; GetPaymentTermsDesc("Payment Terms Code")) { }
            column(ExternalDocumentNo; "Vendor Invoice No.") { }
            column(CompanyName; UpperCase(CompanyInformation.Name)) { }
            column(CompanyAddress; UpperCase(CompanyInformation.Address)) { }
            column(CompanyAddress2; UpperCase(CompanyInformation.City + ' ' + CompanyInformation.County + ', ' + CompanyInformation."Post Code")) { }
            column(CompanyPhone; UpperCase('PHONE: ' + CompanyInformation."Phone No.")) { }
            column(CompanyFax; UpperCase('FAX: ' + CompanyInformation."Fax No.")) { }
            column(CompanyLogo; CompanyInformation.Picture) { }
            column(OrderNo; "Order No.") { }
            column(TotalPieces; TotalPieces) { }
            column(TotalPrice; format(TotalPrice, 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
            column(TotalItemChargesAmount; format(TotalItemChargesAmount, 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
            column(ShowItemCharges; ShowItemCharges) { }

            dataitem(Line; "Purch. Inv. Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Header;
                UseTemporary = true;

                column(LineNo; "Line No.") { }
                column(ItemNo; "No.") { }
                column(ItemGTIN; ItemGTIN) { }
                column(Description; Description) { }
                column(ItemReferenceNo; "Item Reference No.") { }
                column(Quantity; Quantity) { }
                column(UnitOfMeasure; "Unit of Measure") { }
                column(UnitCost; format("Unit Cost", 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
                column(Amount; format(Amount, 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
                column(Amount_Including_VAT; format("Amount Including VAT", 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
                column(ItemChargeAmount; format("Job Unit Price", 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
                column(ItemTotalPrice; format("Job Total Price", 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }
                dataitem(LineDetails; "Value Entry")
                {
                    DataItemLink = "Item Ledger Entry No." = field("Line No.");
                    DataItemLinkReference = Line;
                    DataItemTableView = sorting("Source No.");
                    UseTemporary = true;

                    column(LineDetailsDescription; LineDetails.Description) { }
                    column(LineDetailsCostPerUnit; LineDetails."Cost per Unit") { }
                    column(LineDetailsCostAmountActual; LineDetails."Cost Amount (Actual)") { }
                }
                trigger OnAfterGetRecord()
                var
                    Item: Record Item;
                begin
                    ItemGTIN := '';
                    if (Line.Type = Line.Type::Item) and Item.Get(Line."No.") then
                        ItemGTIN := Item.GTIN;
                end;

            }
            dataitem(ValueEntry; "Value Entry")
            {
                DataItemLink = "No." = field("No.");
                DataItemLinkReference = Header;
                DataItemTableView = sorting("Source No.");
                UseTemporary = true;

                column(VE_ItemNo; "Item No.") { }
                column(VE_ItemChargeNo; "Item Charge No.") { }
                column(VE_Description; Description) { }
                column(VE_CostPerUnit; "Cost per Unit") { }
                column(VE_Quantity; "Valued Quantity") { }
                column(VE_CostAmountActual; "Cost Amount (Actual)") { }
                column(VE_DocumentNo; "Document No.") { }
                column(VE_ExternalDocumentNo; "External Document No.") { }
                column(VE_PostingDate; format("Posting Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
                column(VE_SourceNo; "Source No.") { }
                column(VE_TotalInvoiceAmount; format("Cost Amount (Expected)", 0, '<Precision,2:2><Sign><Integer><Decimals>')) { }

                trigger OnAfterGetRecord()
                begin
                    TotalItemChargesAmount += "Cost Amount (Actual)";
                end;
            }

            trigger OnAfterGetRecord()
            var
                Vendor: Record Vendor;
                PurchInvoiceLine: Record "Purch. Inv. Line";
                FormatAddr: Codeunit "Format Address";
                i: Integer;
                Skip: Boolean;
            begin
                TotalItemChargesAmount := 0;
                FormatAddr.PurchInvBuyFrom(VendAddr, Header);
                Skip := false;
                if Vendor.Get(Header."Buy-from Vendor No.") then
                    for i := 1 to 8 do begin
                        if not Skip and (VendAddr[i] = '') then begin
                            VendAddr[i] := 'Phone: ' + Vendor."Phone No.";
                            Skip := true;
                        end;
                    end;

                FormatAddr.PurchInvShipTo(ShipToAddr, Header);
                Skip := false;
                if Vendor.Get(Header."Buy-from Vendor No.") then
                    for i := 1 to 8 do begin
                        if not Skip and (ShipToAddr[i] = '') then begin
                            ShipToAddr[i] := 'Phone: ' + Vendor."Phone No.";
                            Skip := true;
                        end;
                    end;

                i := 0;
                TotalPieces := 0;
                TotalPrice := 0;

                PurchInvoiceLine.SetCurrentKey(Description, "No.");
                PurchInvoiceLine.SetRange("Document No.", Header."No.");
                PurchInvoiceLine.SetFilter(Quantity, '<>0');
                PurchInvoiceLine.FindSet();
                repeat
                    Skip := false;
                    TotalPieces += PurchInvoiceLine.Quantity;
                    TotalPrice += PurchInvoiceLine.Amount;

                    if not Skip then begin
                        i += 1;
                        Line := PurchInvoiceLine;
                        Line."Job Unit Price" := GetItemChargeAmount(PurchInvoiceLine);
                        Line."Job Total Price" := Line."Job Unit Price" + Line."Unit Cost";
                        Line."Line No." := i;
                        Line.Insert();
                    end;
                until PurchInvoiceLine.Next() = 0;

                ShowItemCharges := CaclItemCharges();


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
                    ShowCaption = false;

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

    rendering
    {
        layout(Default)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50112.ELBPurchaseInvoice.rdlc';
            Caption = 'ELB Purchase Invoice';
            Summary = 'RDLC Default Layout';
        }
        layout(Detailed)
        {
            Type = RDLC;
            LayoutFile = './src/Report/RDLC/Rep50112.ELBPurchaseInvoiceDetailed.rdlc';
            Caption = 'ELB Detailed Purchase Invoice';
            Summary = 'RDLC Detailed Layout';
        }
    }

    trigger OnPreReport()
    begin
        NumberOfCopies := 1;
        CompanyInformation.SetAutoCalcFields(Picture);
        CompanyInformation.Get();

        ValueEntry.FilterGroup(3);
        ValueEntry.SetFilter("Item Charge No.", '<>%1', '');
        ValueEntry.FilterGroup(0);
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

    local procedure CaclItemCharges() Result: Boolean
    var
        ValueEntryLocal: Record "Value Entry";
        ValueEntryLocal2: Record "Value Entry";
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ValueEntryLocal.SetRange("Document No.", Header."No.");
        ValueEntryLocal.SetRange("Posting Date", Header."Posting Date");
        if ValueEntryLocal.FindSet() then
            repeat
                ValueEntryLocal2.SetRange("Item Ledger Entry No.", ValueEntryLocal."Item Ledger Entry No.");
                ValueEntryLocal2.SetFilter("Item Charge No.", '<>%1', '');
                if ValueEntryLocal2.FindSet() then
                    repeat
                        Result := true;
                        ValueEntry.Reset();
                        ValueEntry.SetRange("Source Type", ValueEntryLocal2."Source Type");
                        ValueEntry.SetRange("Source No.", ValueEntryLocal2."Source No.");
                        ValueEntry.SetRange("Document No.", ValueEntryLocal2."Document No.");
                        ValueEntry.SetRange("Posting Date", ValueEntryLocal2."Posting Date");
                        ValueEntry.SetRange("Item Charge No.", ValueEntryLocal2."Item Charge No.");
                        if ValueEntry.FindFirst() then begin
                            ValueEntry."Cost Amount (Actual)" += ValueEntryLocal2."Cost Amount (Actual)";
                            ValueEntry.Modify();
                        end else begin
                            ValueEntry := ValueEntryLocal2;
                            GlobalVEEntryNo += 1;
                            ValueEntry."Entry No." := GlobalVEEntryNo;
                            ValueEntry."No." := Header."No.";
                            ValueEntry."Cost Amount (Expected)" := GetSrcDocuemtTotalAmount(ValueEntry."Document No.");
                            ValueEntry.Insert();
                        end;
                    until ValueEntryLocal2.Next() = 0;
            until ValueEntryLocal.Next() = 0;
    end;

    local procedure GetSrcDocuemtTotalAmount(DocumentNo: Code[20]): Decimal
    var
        PurchInvHeader: Record "Purch. Inv. Header";
    begin
        if PurchInvHeader.Get(DocumentNo) then begin
            PurchInvHeader.CalcFields("Amount Including VAT");
            exit(PurchInvHeader."Amount Including VAT");
        end;

        exit(0);
    end;

    local procedure GetItemChargeAmount(var PurchInvLine: Record "Purch. Inv. Line"): Decimal
    var
        ValueEntryLocal: Record "Value Entry";
        ValueEntryLocal2: Record "Value Entry";
        ItemChargeAmount: Decimal;
    begin
        ValueEntryLocal.SetCurrentKey("Document No.", "Document Line No.", "Document Type");
        ValueEntryLocal.SetRange("Document Type", ValueEntryLocal."Document Type"::"Purchase Invoice");
        ValueEntryLocal.SetRange("Document No.", PurchInvLine."Document No.");
        ValueEntryLocal.SetRange("Document Line No.", PurchInvLine."Line No.");
        if not ValueEntryLocal.FindFirst() then
            exit(0);

        ValueEntryLocal2.SetCurrentKey("Item Ledger Entry No.", "Entry Type");
        ValueEntryLocal2.SetRange("Item Ledger Entry No.", ValueEntryLocal."Item Ledger Entry No.");
        ValueEntryLocal2.SetRange("Entry Type", ValueEntryLocal2."Entry Type"::"Direct Cost");
        if ValueEntryLocal2.FindSet() then
            repeat
                if ValueEntryLocal2."Entry No." <> ValueEntryLocal."Entry No." then begin
                    ItemChargeAmount += ValueEntryLocal2."Cost per Unit";
                end;
            until ValueEntryLocal2.Next() = 0;

        exit(ItemChargeAmount);
    end;

    var
        CompanyInformation: Record "Company Information";
        VendAddr: array[8] of Text[100];
        ShipToAddr: array[8] of Text[100];
        ShowShippingAddr: Boolean;
        TotalPieces: Decimal;
        TotalPrice: Decimal;
        NumberOfCopies: Integer;
        TotalItemChargesAmount: Decimal;
        ShowItemCharges: Boolean;
        ItemGTIN: Text[50];
        GlobalVEEntryNo: Integer;
}
