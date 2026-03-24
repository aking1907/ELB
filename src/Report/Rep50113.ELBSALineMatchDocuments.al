report 50113 "ELB SA Line Match Documents"
{
    ApplicationArea = All;
    Caption = 'ELB SA Line Match Documents';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = Excel;
    ExcelLayout = './src/Report/EXCEL/Rep50113.ELBSALineMatchDocuments.xlsx';
    dataset
    {
        dataitem(ELBSalesAnalysisLine; "ELB Sales Analysis Line")
        {
            RequestFilterFields = "Entry Type", "Document Date", "Source No.";
            column(EntryNo; "Entry No.") { }
            column(EntryType; "Entry Type") { }
            column(DocumentDate; "Document Date") { }
            column(PostingDate; "Posting Date") { }
            column(ItemNo; "Item No.") { }
            column(ItemBaseUoM; ItemBaseUoM) { }
            column(ItemDescription; "Item Description") { }
            column(Quantity; Quantity) { DecimalPlaces = 0 : 2; }
            column(OriginalQuantity; "Original Quantity") { DecimalPlaces = 0 : 2; }
            column(CalcQuantity; "Calc. Quantity") { DecimalPlaces = 0 : 2; }
            column(InvoiceNo; "Invoice No.") { }
            column(InvoiceLineNo; "Invoice Line No.") { }
            column(InvoiceExists; InvoiceExists) { }
            column(InvoiceQuantity; InvoiceQuantity) { DecimalPlaces = 0 : 2; }
            column(InvoiceUoM; InvoiceUoM) { }
            column(OrderNo; "Order No.") { }
            column(OrderLineNo; "Order Line No.") { }
            column(OrderExists; OrderExists) { }
            column(OrderQuantity; OrderQuantity) { DecimalPlaces = 0 : 2; }
            column(OrderQuantityBase; OrderQuantityBase) { DecimalPlaces = 0 : 2; }
            column(OrderUoM; OrderUoM) { }
            column(ShipmentNo; ShipmentNo) { }
            column(ShipmentLineNo; ShipmentLineNo) { }
            column(ShipmentExists; ShipmentExists) { }
            column(ShipmentQuantity; ShipmentQuantity) { DecimalPlaces = 0 : 2; }
            column(ShipmentQuantityBase; ShipmentQuantityBase) { DecimalPlaces = 0 : 2; }
            column(ShipmentUoM; ShipmentUoM) { }
            column(ReceiptNo; ReceiptNo) { }
            column(ReceiptLineNo; ReceiptLineNo) { }
            column(ReceiptExists; ReceiptExists) { }
            column(ReceiptQuantity; ReceiptQuantity) { DecimalPlaces = 0 : 2; }
            column(ReceiptQuantityBase; ReceiptQuantityBase) { DecimalPlaces = 0 : 2; }
            column(ReceiptUoM; ReceiptUoM) { }
            column(ItemLedgerEntryNo; "Item Ledger Entry No.") { }
            column(ILEQuantity; ILEQuantity) { }
            column(ILEUoM; ILEUoM) { }


            trigger OnAfterGetRecord()
            begin
                MatchDocuments();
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

    trigger OnPreReport()
    begin
        GeneralLedgerSetup.Get();
    end;

    local procedure MatchDocuments()
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        PurchInvLine: Record "Purch. Inv. Line";
        SalesShipmentLine: Record "Sales Shipment Line";
        PurchRcptLine: Record "Purch. Rcpt. Line";
        SalesLine: Record "Sales Line";
        PurchaseLine: Record "Purchase Line";
        ItemLedgerEntry: Record "Item Ledger Entry";
        Item: Record Item;
    begin
        ItemBaseUoM := '';
        InvoiceQuantity := 0;
        OrderExists := false;
        OrderQuantity := 0;
        OrderQuantityBase := 0;
        OrderUoM := '';
        InvoiceExists := false;
        InvoiceUoM := '';
        ShipmentNo := '';
        ShipmentLineNo := 0;
        ShipmentExists := false;
        ShipmentQuantity := 0;
        ShipmentQuantityBase := 0;
        ShipmentUoM := '';
        ReceiptNo := '';
        ReceiptLineNo := 0;
        ReceiptExists := false;
        ReceiptQuantity := 0;
        ReceiptQuantityBase := 0;
        ReceiptUoM := '';
        ILEQuantity := 0;
        ILEUoM := '';

        if (ELBSalesAnalysisLine.Quantity = 0) or (ELBSalesAnalysisLine.Type = ELBSalesAnalysisLine.Type::Manual) then
            CurrReport.Skip();

        if Item.Get(ELBSalesAnalysisLine."Item No.") then
            ItemBaseUoM := Item."Base Unit of Measure";

        if ELBSalesAnalysisLine."Entry Type" = ELBSalesAnalysisLine."Entry Type"::Purchase then begin
            if PurchInvLine.Get(ELBSalesAnalysisLine."Invoice No.", ELBSalesAnalysisLine."Invoice Line No.") then begin
                InvoiceExists := true;
                InvoiceQuantity := PurchInvLine.Quantity;
                InvoiceUoM := PurchInvLine."Unit of Measure Code";
            end;

            if ELBSalesAnalysisLine."Item Ledger Entry No." > 0 then begin
                PurchRcptLine.SetRange("Item Rcpt. Entry No.", ELBSalesAnalysisLine."Item Ledger Entry No.");
                if PurchRcptLine.FindFirst() then begin
                    ReceiptNo := PurchRcptLine."Document No.";
                    ReceiptLineNo := PurchRcptLine."Line No.";
                    ReceiptExists := true;
                    ReceiptQuantity := PurchRcptLine.Quantity;
                    ReceiptQuantityBase := PurchRcptLine."Quantity (Base)";
                    ReceiptUoM := PurchRcptLine."Unit of Measure Code";

                    if ReceiptQuantity = ReceiptQuantityBase then CurrReport.Skip();
                end;
            end;

            if PurchaseLine.Get(PurchaseLine."Document Type"::Order, ELBSalesAnalysisLine."Order No.", ELBSalesAnalysisLine."Order Line No.") then begin
                OrderExists := true;
                OrderQuantity := PurchaseLine.Quantity;
                OrderQuantityBase := PurchaseLine."Quantity (Base)";
                OrderUoM := PurchaseLine."Unit of Measure Code";

                if not ReceiptExists and (OrderQuantityBase = ELBSalesAnalysisLine.Quantity) then CurrReport.Skip();
            end;
        end;

        if ELBSalesAnalysisLine."Entry Type" = ELBSalesAnalysisLine."Entry Type"::Sales then begin
            if SalesInvoiceLine.Get(ELBSalesAnalysisLine."Invoice No.", ELBSalesAnalysisLine."Invoice Line No.") then begin
                InvoiceExists := true;
                InvoiceQuantity := SalesInvoiceLine.Quantity;
                InvoiceUoM := SalesInvoiceLine."Unit of Measure Code";
            end;

            if ELBSalesAnalysisLine."Item Ledger Entry No." > 0 then begin
                SalesShipmentLine.SetRange("Item Shpt. Entry No.", ELBSalesAnalysisLine."Item Ledger Entry No.");
                if SalesShipmentLine.FindFirst() then begin
                    ShipmentNo := SalesShipmentLine."Document No.";
                    ShipmentLineNo := SalesShipmentLine."Line No.";
                    ShipmentExists := true;
                    ShipmentQuantity := SalesShipmentLine.Quantity;
                    ShipmentQuantityBase := SalesShipmentLine."Quantity (Base)";
                    ShipmentUoM := SalesShipmentLine."Unit of Measure Code";

                    if ShipmentQuantity = ShipmentQuantityBase then CurrReport.Skip();
                end;
            end;

            if SalesLine.Get(SalesLine."Document Type"::Order, ELBSalesAnalysisLine."Order No.", ELBSalesAnalysisLine."Order Line No.") then begin
                OrderExists := true;
                OrderQuantity := SalesLine.Quantity;
                OrderQuantityBase := SalesLine."Quantity (Base)";
                OrderUoM := SalesLine."Unit of Measure Code";

                if not ShipmentExists and (OrderQuantityBase = ELBSalesAnalysisLine.Quantity) then CurrReport.Skip();
            end;
        end;

        if ItemLedgerEntry.Get(ELBSalesAnalysisLine."Item Ledger Entry No.") then
            ILEQuantity := Abs(ItemLedgerEntry.Quantity);

    end;


    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        ItemBaseUoM: Code[10];
        InvoiceQuantity: Decimal;
        OrderExists: Boolean;
        OrderQuantity: Decimal;
        OrderQuantityBase: Decimal;
        OrderUoM: Code[10];
        InvoiceExists: Boolean;
        InvoiceUoM: Code[10]
;
        ShipmentNo: Text[30];
        ShipmentLineNo: Integer;
        ShipmentExists: Boolean;
        ShipmentQuantity: Decimal;
        ShipmentQuantityBase: Decimal;
        ShipmentUoM: Code[10];
        ReceiptNo: Text[30];
        ReceiptLineNo: Integer;
        ReceiptExists: Boolean;
        ReceiptQuantity: Decimal;
        ReceiptQuantityBase: Decimal;
        ReceiptUoM: Code[10];
        ILEQuantity: Decimal;
        ILEUoM: Code[10];

}
