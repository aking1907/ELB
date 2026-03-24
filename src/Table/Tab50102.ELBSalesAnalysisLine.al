table 50102 "ELB Sales Analysis Line"
{
    Caption = 'ELB Sales Analysis Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Entry Type"; Enum "ELB Analysis Entry Type")
        {
            Caption = 'Entry Type';
        }
        field(4; "Order No."; Code[20])
        {
            Caption = 'Order No.';
        }
        field(5; "Order Line No."; Integer)
        {
            Caption = 'Order Line No.';
        }
        field(6; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            ValidateTableRelation = false;
            TableRelation = Item."No.";
        }
        field(7; "Item Description"; Text[100])
        {
            Caption = 'Item Description';
        }
        field(8; "Hash Code"; Text[100])
        {
            Caption = 'Hash Code';
        }
        field(9; "Invoice No."; Code[20])
        {
            Caption = 'Invoice No.';
            ValidateTableRelation = false;
            TableRelation = if ("Entry Type" = const(Sales)) "Sales Invoice Header"."No."
            else
            if ("Entry Type" = const(Purchase)) "Purch. Inv. Header"."No.";
        }
        field(10; "Invoice Line No."; Integer)
        {
            Caption = 'Invoice Line No.';
        }
        field(11; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(12; "Original Quantity"; Decimal)
        {
            Caption = 'Original Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(13; "Calc. Quantity"; Decimal)
        {
            Caption = 'Backorder Qty.';
            DecimalPlaces = 0 : 5;
        }
        field(14; "Source No."; Code[20])
        {
            Caption = 'Source No.';
        }
        field(15; "Source Name"; Text[100])
        {
            Caption = 'Source Name';
        }
        field(16; "Source City"; Text[50])
        {
            Caption = 'City';
        }
        field(17; "Source State"; Text[5])
        {
            Caption = 'State';
        }
        field(20; Cost; Decimal)
        {
            Caption = 'Unit Cost';
            DecimalPlaces = 2 : 5;
        }
        field(21; Price; Decimal)
        {
            Caption = 'Unit Price';
            DecimalPlaces = 2 : 5;
        }
        field(22; "Gross Profit"; Decimal)
        {
            Caption = 'Gross Profit ($)';
            DecimalPlaces = 2 : 5;
        }
        field(23; Margin; Decimal)
        {
            Caption = 'Margin (%)';
            DecimalPlaces = 2 : 5;
        }
        field(24; "Retail Price"; Decimal)
        {
            Caption = 'Retail Price';
            DecimalPlaces = 2 : 5;
        }
        field(25; "Sales Amount (Actual)"; Decimal)
        {
            Caption = 'Ext. Sales Amount';
            DecimalPlaces = 2 : 5;
        }
        field(26; "Cost Amount (Actual)"; Decimal)
        {
            Caption = 'Ext. Cost Amount';
            DecimalPlaces = 2 : 5;
        }
        field(30; "Dimension Set ID"; Integer)
        {
            Caption = 'Dimension Set ID';

            trigger OnValidate()
            var
                DimensionSetEntry: Record "Dimension Set Entry";
                GeneralLedgerSetup: Record "General Ledger Setup";
            begin
                GeneralLedgerSetup.Get();

                //Dimension 1 Code
                Rec."Dimension 1 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 1 Code") then begin
                    Rec."Dimension 1 Code" := DimensionSetEntry."Dimension Value Code";
                end;
                //Dimension 2 Code
                Rec."Dimension 2 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 2 Code") then begin
                    Rec."Dimension 2 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 3 Code
                Rec."Dimension 3 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 3 Code") then begin
                    Rec."Dimension 3 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 4 Code
                Rec."Dimension 4 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 4 Code") then begin
                    Rec."Dimension 4 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 5 Code
                Rec."Dimension 5 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 5 Code") then begin
                    Rec."Dimension 5 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 6 Code
                Rec."Dimension 6 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 6 Code") then begin
                    Rec."Dimension 6 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 7 Code
                Rec."Dimension 7 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 7 Code") then begin
                    Rec."Dimension 7 Code" := DimensionSetEntry."Dimension Value Code";
                end;

                //Dimension 8 Code
                Rec."Dimension 8 Code" := '';
                if DimensionSetEntry.Get(Rec."Dimension Set ID", GeneralLedgerSetup."Shortcut Dimension 8 Code") then begin
                    Rec."Dimension 8 Code" := DimensionSetEntry."Dimension Value Code";
                end;
            end;
        }
        field(31; "Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,2,1';
            Caption = 'Dimension 1 Code';
        }
        field(32; "Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,2,2';
            Caption = 'Dimension 2 Code';
        }
        field(33; "Dimension 3 Code"; Code[20])
        {
            CaptionClass = '1,2,3';
            Caption = 'Dimension 3 Code';
        }
        field(34; "Dimension 4 Code"; Code[20])
        {
            CaptionClass = '1,2,4';
            Caption = 'Dimension 4 Code';
        }
        field(35; "Dimension 5 Code"; Code[20])
        {
            CaptionClass = '1,2,5';
            Caption = 'Dimension 5 Code';
        }
        field(36; "Dimension 6 Code"; Code[20])
        {
            CaptionClass = '1,2,6';
            Caption = 'Dimension 6 Code';
        }
        field(37; "Dimension 7 Code"; Code[20])
        {
            CaptionClass = '1,2,7';
            Caption = 'Dimension 7 Code';
        }
        field(38; "Dimension 8 Code"; Code[20])
        {
            CaptionClass = '1,2,8';
            Caption = 'Dimension 8 Code';
        }
        field(40; "Item Ledger Entry No."; Integer)
        {
            Caption = 'Item Ledger Entry No.';
            ValidateTableRelation = false;
            TableRelation = "Item Ledger Entry";
        }
        field(41; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(42; "Order Date"; Date)
        {
            Caption = 'Order Date';
        }
        field(43; "Document Date"; Date)
        {
            Caption = 'Document Date';
        }
        field(44; "Reference No."; Code[50])
        {
            Caption = 'Reference No.';
        }
        field(45; Type; Enum "ELB Entry Type")
        {
            Caption = 'Type';
        }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Key1; "Hash Code") { }
        key(Key2; "Item Ledger Entry No.") { }
        key(Key3; "Entry type", "Item No.") { }
    }

    procedure GenerateHash(OrderNo: Code[20]; ItemNo: Code[20]; LineNo: Decimal): Text[100]
    var
        CryptographyManagement: Codeunit "Cryptography Management";
        Body: Text;
    begin
        Body := OrderNo + ItemNo + Format(LineNo);
        exit(CopyStr(CryptographyManagement.GenerateHash(Body, 0), 1, 100));
    end;

    procedure UpsertLine(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        HashCode: Text[100];
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then exit;

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if SalesLine.FindSet() then
            repeat
                HashCode := GenerateHash(SalesLine."Document No.", SalesLine."No.", SalesLine."Line No.");
                SalesAnalysisLine.Reset();
                SalesAnalysisLine.SetCurrentKey("Hash Code");
                SalesAnalysisLine.FilterGroup(2);
                SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                SalesAnalysisLine.FilterGroup(0);
                SalesAnalysisLine.SetRange("Hash Code", HashCode);
                if SalesAnalysisLine.FindLast() then;

                SalesAnalysisLine."Entry Type" := SalesAnalysisLine."Entry Type"::Sales;
                SalesAnalysisLine."Order No." := SalesLine."Document No.";
                SalesAnalysisLine."Order Line No." := SalesLine."Line No.";
                SalesAnalysisLine."Item No." := SalesLine."No.";
                SalesAnalysisLine."Item Description" := SalesLine.Description;
                SalesAnalysisLine."Hash Code" := HashCode;
                SalesAnalysisLine."Source No." := SalesHeader."Sell-to Customer No.";
                SalesAnalysisLine."Source Name" := SalesHeader."Sell-to Customer Name";
                SalesAnalysisLine."Source City" := SalesHeader."Sell-to City";
                SalesAnalysisLine."Source State" := SalesHeader."Sell-to County";
                if SalesLine."Qty. per Unit of Measure" <> 0 then
                    SalesAnalysisLine.Price := SalesLine."Unit Price" / SalesLine."Qty. per Unit of Measure";
                SalesAnalysisLine."Retail Price" := SalesLine."ELB Retail Price";
                SalesAnalysisLine.Validate("Dimension Set ID", SalesLine."Dimension Set ID");

                if SalesAnalysisLine.IsEmpty() then begin
                    SalesAnalysisLine."Entry No." := 0;
                    SalesAnalysisLine."Original Quantity" := SalesLine."Quantity (Base)";
                    SalesAnalysisLine.Insert(true);
                end else begin
                    if SalesAnalysisLine."Original Quantity" < SalesLine."Quantity (Base)" then
                        SalesAnalysisLine."Original Quantity" := SalesLine."Quantity (Base)";

                    SalesAnalysisLine.Modify();
                end;
            until SalesLine.Next() = 0;
    end;

    procedure UpsertLine(var PurchaseHeader: Record "Purchase Header")
    var
        PurchaseLine: Record "Purchase Line";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        HashCode: Text[100];
    begin
        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Order then exit;

        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchaseLine.SetRange(Type, PurchaseLine.Type::Item);
        if PurchaseLine.FindSet() then
            repeat
                HashCode := GenerateHash(PurchaseLine."Document No.", PurchaseLine."No.", PurchaseLine."Line No.");
                SalesAnalysisLine.Reset();
                SalesAnalysisLine.SetCurrentKey("Hash Code");
                SalesAnalysisLine.FilterGroup(2);
                SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                SalesAnalysisLine.FilterGroup(0);
                SalesAnalysisLine.SetRange("Hash Code", HashCode);
                if SalesAnalysisLine.FindLast() then;

                SalesAnalysisLine."Entry Type" := SalesAnalysisLine."Entry Type"::Purchase;
                SalesAnalysisLine."Order No." := PurchaseLine."Document No.";
                SalesAnalysisLine."Order Line No." := PurchaseLine."Line No.";
                SalesAnalysisLine."Item No." := PurchaseLine."No.";
                SalesAnalysisLine."Item Description" := PurchaseLine.Description;
                SalesAnalysisLine."Hash Code" := HashCode;
                SalesAnalysisLine."Source No." := PurchaseHeader."Buy-from Vendor No.";
                SalesAnalysisLine."Source Name" := PurchaseHeader."Buy-from Vendor Name";
                SalesAnalysisLine."Source City" := PurchaseHeader."Buy-from City";
                SalesAnalysisLine."Source State" := PurchaseHeader."Buy-from County";
                if PurchaseLine."Qty. per Unit of Measure" <> 0 then
                    SalesAnalysisLine.Cost := PurchaseLine."Unit Cost" / PurchaseLine."Qty. per Unit of Measure";
                SalesAnalysisLine."Retail Price" := 0;
                SalesAnalysisLine.Validate("Dimension Set ID", PurchaseLine."Dimension Set ID");

                if SalesAnalysisLine.IsEmpty() then begin
                    SalesAnalysisLine."Entry No." := 0;
                    SalesAnalysisLine."Original Quantity" := PurchaseLine."Quantity (Base)";
                    SalesAnalysisLine.Insert(true);
                end else begin
                    if SalesAnalysisLine."Original Quantity" < PurchaseLine."Quantity (Base)" then
                        SalesAnalysisLine."Original Quantity" := PurchaseLine."Quantity (Base)";

                    SalesAnalysisLine.Modify();
                end;
            until PurchaseLine.Next() = 0;
    end;

    procedure UpdateLineAfterSalesPost(SalesInvoiceNo: Code[20]; SalesShptHdrNo: Code[20])
    var
        SalesShptHeader: Record "Sales Shipment Header";
        SalesShptLine: Record "Sales Shipment Line";
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        ItemLedgerEntry: Record "Item Ledger Entry";
        SalesHeader: Record "Sales Header";
        SalesHeaderTmp: Record "Sales Header" temporary;
        DeleteProcessedOrderCU: Codeunit "ELB Delete Processed Order";
        HashCode: Text[100];
    begin
        if SalesShptHeader.Get(SalesShptHdrNo) then begin
            SalesShptLine.SetRange("Document No.", SalesShptHdrNo);
            SalesShptLine.SetRange(Type, SalesShptLine.Type::Item);
            if SalesShptLine.FindSet() then
                repeat
                    if SalesHeader.Get(SalesHeader."Document Type"::Order, SalesShptLine."Order No.") then begin
                        SalesHeaderTmp := SalesHeader;
                        if SalesHeaderTmp.Insert() then;
                    end;

                    HashCode := GenerateHash(SalesShptLine."Order No.", SalesShptLine."No.", SalesShptLine."Order Line No.");
                    SalesAnalysisLine.Reset();
                    SalesAnalysisLine.SetCurrentKey("Hash Code");
                    SalesAnalysisLine.FilterGroup(2);
                    SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                    SalesAnalysisLine.FilterGroup(0);
                    SalesAnalysisLine.SetRange("Hash Code", HashCode);
                    if SalesAnalysisLine.FindLast() then begin
                        SalesAnalysisLine.Quantity := SalesShptLine."Quantity (Base)";
                        SalesAnalysisLine."Calc. Quantity" := SalesAnalysisLine."Original Quantity" - SalesAnalysisLine.Quantity;
                        SalesAnalysisLine."Posting Date" := SalesShptHeader."Posting Date";
                        SalesAnalysisLine."Document Date" := SalesShptHeader."Document Date";
                        SalesAnalysisLine."Order Date" := SalesShptHeader."Order Date";
                        SalesAnalysisLine."Reference No." := SalesShptLine."Item Reference No.";

                        ItemLedgerEntry.SetCurrentKey("Document No.", "Document Type", "Document Line No.");
                        ItemLedgerEntry.SetRange("Document No.", SalesShptLine."Document No.");
                        ItemLedgerEntry.SetRange("Document Type", ItemLedgerEntry."Document Type"::"Sales Shipment");
                        ItemLedgerEntry.SetRange("Document Line No.", SalesShptLine."Line No.");
                        if ItemLedgerEntry.FindFirst() then
                            SalesAnalysisLine.Validate("Item Ledger Entry No.", ItemLedgerEntry."Entry No.");

                        SalesAnalysisLine.Modify();
                        SalesAnalysisLine.RecalculateProfit();
                    end;
                until SalesShptLine.Next() = 0;
        end;

        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceNo);
        SalesInvoiceLine.SetRange(Type, SalesInvoiceLine.Type::Item);
        if SalesInvoiceLine.FindSet() then
            repeat
                if SalesHeader.Get(SalesHeader."Document Type"::Order, SalesInvoiceLine."Order No.") then begin
                    SalesHeaderTmp := SalesHeader;
                    if SalesHeaderTmp.Insert() then;
                end;

                HashCode := GenerateHash(SalesInvoiceLine."Order No.", SalesInvoiceLine."No.", SalesInvoiceLine."Order Line No.");
                SalesAnalysisLine.Reset();
                SalesAnalysisLine.SetCurrentKey("Hash Code");
                SalesAnalysisLine.FilterGroup(2);
                SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                SalesAnalysisLine.FilterGroup(0);
                SalesAnalysisLine.SetRange("Hash Code", HashCode);
                if SalesAnalysisLine.FindLast() then begin
                    SalesAnalysisLine."Invoice No." := SalesInvoiceLine."Document No.";
                    SalesAnalysisLine."Invoice Line No." := SalesInvoiceLine."Line No.";
                    SalesAnalysisLine.Cost := SalesInvoiceLine."Unit Cost" / SalesInvoiceLine."Qty. per Unit of Measure";
                    SalesAnalysisLine.Modify();
                end;
            until SalesInvoiceLine.Next() = 0;

        //Delete Orders
        if SalesHeaderTmp.FindSet() then
            repeat
                Commit();
                DeleteProcessedOrderCU.SetRecord(SalesHeaderTmp);
                if DeleteProcessedOrderCU.Run() then;
            until SalesHeaderTmp.Next() = 0;
    end;

    procedure UpdateLineAfterPurchPost(PurchInvHdrNo: Code[20]; PurchRcpHdrNo: Code[20])
    var
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        PurchRcptLine: Record "Purch. Rcpt. Line";
        PurchInvLine: Record "Purch. Inv. Line";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        ItemLedgerEntry: Record "Item Ledger Entry";
        PurchaseHeader: Record "Purchase Header";
        PurchaseHeaderTmp: Record "Purchase Header" temporary;
        DeleteProcessedOrderCU: Codeunit "ELB Delete Processed Order";
        HashCode: Text[100];
    begin
        if PurchRcptHeader.Get(PurchRcpHdrNo) then begin
            PurchRcptLine.SetRange("Document No.", PurchRcpHdrNo);
            PurchRcptLine.SetRange(Type, PurchRcptLine.Type::Item);
            if PurchRcptLine.FindSet() then
                repeat
                    if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, PurchRcptLine."Order No.") then begin
                        PurchaseHeaderTmp := PurchaseHeader;
                        if PurchaseHeaderTmp.Insert() then;
                    end;

                    HashCode := GenerateHash(PurchRcptHeader."Order No.", PurchRcptLine."No.", PurchRcptLine."Order Line No.");
                    SalesAnalysisLine.Reset();
                    SalesAnalysisLine.SetCurrentKey("Hash Code");
                    SalesAnalysisLine.FilterGroup(2);
                    SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                    SalesAnalysisLine.FilterGroup(0);
                    SalesAnalysisLine.SetRange("Hash Code", HashCode);
                    if SalesAnalysisLine.FindLast() then begin
                        SalesAnalysisLine.Quantity := PurchRcptLine."Quantity (Base)";
                        SalesAnalysisLine."Calc. Quantity" := SalesAnalysisLine."Original Quantity" - SalesAnalysisLine.Quantity;
                        SalesAnalysisLine."Posting Date" := PurchRcptHeader."Posting Date";
                        SalesAnalysisLine."Document Date" := PurchRcptHeader."Document Date";
                        SalesAnalysisLine."Order Date" := PurchRcptHeader."Order Date";
                        SalesAnalysisLine."Reference No." := PurchRcptLine."Item Reference No.";

                        ItemLedgerEntry.SetCurrentKey("Document No.", "Document Type", "Document Line No.");
                        ItemLedgerEntry.SetRange("Document No.", PurchRcptLine."Document No.");
                        ItemLedgerEntry.SetRange("Document Type", ItemLedgerEntry."Document Type"::"Purchase Receipt");
                        ItemLedgerEntry.SetRange("Document Line No.", PurchRcptLine."Line No.");
                        if ItemLedgerEntry.FindFirst() then
                            SalesAnalysisLine."Item Ledger Entry No." := ItemLedgerEntry."Entry No.";

                        SalesAnalysisLine.Modify();
                        SalesAnalysisLine.RecalculateProfit();
                    end;
                until PurchRcptLine.Next() = 0;
        end;

        PurchInvLine.SetRange("Document No.", PurchInvHdrNo);
        PurchInvLine.SetRange(Type, PurchInvLine.Type::Item);
        if PurchInvLine.FindSet() then
            repeat
                if PurchaseHeader.Get(PurchaseHeader."Document Type"::Order, PurchInvLine."Order No.") then begin
                    PurchaseHeaderTmp := PurchaseHeader;
                    if PurchaseHeaderTmp.Insert() then;
                end;

                HashCode := GenerateHash(PurchInvLine."Order No.", PurchInvLine."No.", PurchInvLine."Order Line No.");
                SalesAnalysisLine.Reset();
                SalesAnalysisLine.SetCurrentKey("Hash Code");
                SalesAnalysisLine.FilterGroup(2);
                SalesAnalysisLine.SetFilter("Hash Code", '<>%1', '');
                SalesAnalysisLine.FilterGroup(0);
                SalesAnalysisLine.SetRange("Hash Code", HashCode);
                if SalesAnalysisLine.FindLast() then begin
                    SalesAnalysisLine."Invoice No." := PurchInvLine."Document No.";
                    SalesAnalysisLine."Invoice Line No." := PurchInvLine."Line No.";
                    SalesAnalysisLine.Modify();
                end;
            until PurchInvLine.Next() = 0;
    end;

    procedure RecalculateProfitByRecordFilters()
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if Rec.GetFilters = '' then Error('');
        SalesAnalysisLine.CopyFilters(Rec);
        // SalesAnalysisLine.SetFilter("Item Ledger Entry No.", '>0');
        if SalesAnalysisLine.FindSet() then
            repeat
                SalesAnalysisLine.RecalculateProfit();
            until SalesAnalysisLine.Next() = 0;
    end;

    procedure RecalculateProfit(ItemLedgerEntryNo: Integer)
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        SalSpmtLine: Record "Sales Shipment Line";
        PurchRcptLine: Record "Purch. Rcpt. Line";
    begin
        if not ItemLedgerEntry.Get(ItemLedgerEntryNo) then exit;

        SalesAnalysisLine.SetCurrentKey("Item Ledger Entry No.");
        SalesAnalysisLine.FilterGroup(2);
        SalesAnalysisLine.SetFilter("Item Ledger Entry No.", '>0');
        SalesAnalysisLine.FilterGroup(0);
        SalesAnalysisLine.SetRange("Item Ledger Entry No.", ItemLedgerEntryNo);
        if not SalesAnalysisLine.FindLast() then exit;

        ItemLedgerEntry.CalcFields("Cost Amount (Actual)", "Sales Amount (Actual)");

        SalesAnalysisLine."Sales Amount (Actual)" := 0;
        SalesAnalysisLine."Gross Profit" := 0;
        SalesAnalysisLine.Margin := 0;
        SalesAnalysisLine."Cost Amount (Actual)" := ItemLedgerEntry."Cost Amount (Actual)";

        if ItemLedgerEntry."Entry Type" = ItemLedgerEntry."Entry Type"::Sale then begin
            SalSpmtLine.SetRange("Item Shpt. Entry No.", SalesAnalysisLine."Item Ledger Entry No.");
            if SalSpmtLine.FindFirst() then begin
                SalesAnalysisLine.Quantity := SalSpmtLine."Quantity (Base)";
                SalesAnalysisLine."Calc. Quantity" := SalesAnalysisLine."Original Quantity" - SalesAnalysisLine.Quantity;
            end;
        end else if ItemLedgerEntry."Entry Type" = ItemLedgerEntry."Entry Type"::Purchase then begin
            PurchRcptLine.SetRange("Item Rcpt. Entry No.", SalesAnalysisLine."Item Ledger Entry No.");
            if PurchRcptLine.FindFirst() then begin
                SalesAnalysisLine.Quantity := PurchRcptLine."Quantity (Base)";
                SalesAnalysisLine."Calc. Quantity" := SalesAnalysisLine."Original Quantity" - SalesAnalysisLine.Quantity;
            end;
        end;

        if SalesAnalysisLine."Entry Type" = SalesAnalysisLine."Entry Type"::Sales then begin
            SalesAnalysisLine."Cost Amount (Actual)" := -ItemLedgerEntry."Cost Amount (Actual)";

            if SalesAnalysisLine.Quantity <> 0 then
                SalesAnalysisLine.Cost := SalesAnalysisLine."Cost Amount (Actual)" / SalesAnalysisLine.Quantity;

            SalesAnalysisLine."Sales Amount (Actual)" := ItemLedgerEntry."Sales Amount (Actual)";
            SalesAnalysisLine."Gross Profit" := SalesAnalysisLine."Sales Amount (Actual)" - SalesAnalysisLine."Cost Amount (Actual)";
            SalesAnalysisLine.Margin := 0;
            if ItemLedgerEntry."Sales Amount (Actual)" <> 0 then
                SalesAnalysisLine.Margin := Round(SalesAnalysisLine."Gross Profit" / ItemLedgerEntry."Sales Amount (Actual)" * 100, 0.01);
        end;

        SalesAnalysisLine.Modify();
    end;

    procedure RecalculateProfit()
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
        SalSpmtLine: Record "Sales Shipment Line";
        PurchRcptLine: Record "Purch. Rcpt. Line";
        SalesLine: Record "Sales Line";
        PurchaseLine: Record "Purchase Line";
        SalesInvLine: Record "Sales Invoice Line";
    begin
        // if Rec."Hash Code" <> '' then
        // if Rec."Entry Type" = Rec."Entry Type"::Sales then begin
        // Rec."Item Ledger Entry No." := 0;
        // Rec."Sales Amount (Actual)" := 0;
        // Rec."Gross Profit" := 0;
        // Rec.Margin := 0;
        // Rec."Cost Amount (Actual)" := 0;
        // Rec.Cost := 0;
        // Rec.Modify();

        // SalSpmtLine.SetRange("No.", Rec."Item No.");
        // SalSpmtLine.SetRange("Order No.", Rec."Order No.");
        // SalSpmtLine.SetRange("Order Line No.", Rec."Order Line No.");
        // if SalSpmtLine.FindFirst() then begin
        //     Rec."Item Ledger Entry No." := SalSpmtLine."Item Shpt. Entry No.";
        //     Rec.Modify();
        // end else
        //     exit;
        // if Rec."Item Ledger Entry No." = 0 then
        //     if SalesInvLine.Get(Rec."Invoice No.", Rec."Invoice Line No.") then
        //         if (SalesInvLine.Quantity = 0) and (SalesInvLine."No." = Rec."Item No.") then begin
        //             Rec.Quantity := 0;
        //             Rec."Calc. Quantity" := Rec."Original Quantity" - Rec.Quantity;
        //             Rec.Modify();
        //             exit;
        //         end;

        // end;

        if not ItemLedgerEntry.Get(Rec."Item Ledger Entry No.") then begin
            if Rec."Entry Type" = Rec."Entry Type"::Sales then
                if SalesLine.Get(SalesLine."Document Type"::Order, Rec."Order No.", Rec."Order Line No.") then begin
                    Rec.Quantity := SalesLine."Quantity (Base)";
                    Rec."Calc. Quantity" := Rec."Original Quantity" - Rec.Quantity;
                    Rec.Modify();
                end else if Rec."Entry Type" = Rec."Entry Type"::Purchase then
                        if PurchaseLine.Get(PurchaseLine."Document Type"::Order, Rec."Order No.", Rec."Order Line No.") then begin
                            Rec.Quantity := PurchaseLine."Quantity (Base)";
                            Rec."Calc. Quantity" := Rec."Original Quantity" - Rec.Quantity;
                            Rec.Modify();
                        end;

            exit;
        end;

        ItemLedgerEntry.CalcFields("Cost Amount (Actual)", "Sales Amount (Actual)");

        Rec."Sales Amount (Actual)" := 0;
        Rec."Gross Profit" := 0;
        Rec.Margin := 0;
        Rec."Cost Amount (Actual)" := ItemLedgerEntry."Cost Amount (Actual)";

        if ItemLedgerEntry."Entry Type" = ItemLedgerEntry."Entry Type"::Sale then begin
            SalSpmtLine.SetRange("Item Shpt. Entry No.", Rec."Item Ledger Entry No.");
            if SalSpmtLine.FindFirst() then begin
                Rec.Quantity := SalSpmtLine."Quantity (Base)";
                Rec."Calc. Quantity" := Rec."Original Quantity" - Rec.Quantity;
            end;
        end else if ItemLedgerEntry."Entry Type" = ItemLedgerEntry."Entry Type"::Purchase then begin
            PurchRcptLine.SetRange("Item Rcpt. Entry No.", Rec."Item Ledger Entry No.");
            if PurchRcptLine.FindFirst() then begin
                Rec.Quantity := PurchRcptLine."Quantity (Base)";
                Rec."Calc. Quantity" := Rec."Original Quantity" - Rec.Quantity;
            end;
        end;

        if Rec."Entry Type" = Rec."Entry Type"::Sales then begin
            Rec."Cost Amount (Actual)" := -ItemLedgerEntry."Cost Amount (Actual)";

            if Rec.Quantity <> 0 then
                Rec.Cost := Rec."Cost Amount (Actual)" / Rec.Quantity;

            Rec."Sales Amount (Actual)" := ItemLedgerEntry."Sales Amount (Actual)";
            Rec."Gross Profit" := Rec."Sales Amount (Actual)" - Rec."Cost Amount (Actual)";
            Rec.Margin := 0;
            if ItemLedgerEntry."Sales Amount (Actual)" <> 0 then
                Rec.Margin := Round(Rec."Gross Profit" / ItemLedgerEntry."Sales Amount (Actual)" * 100, 0.01);
        end;

        Rec.Modify();
    end;
}
