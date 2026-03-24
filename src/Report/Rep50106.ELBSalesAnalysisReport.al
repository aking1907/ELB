report 50106 "ELB Sales Analysis Report"
{
    ApplicationArea = All;
    Caption = 'ELB Sales Analysis Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = Excel;
    ExcelLayout = './src/Report/EXCEL/Rep50106.ELBReportSalesAnalysis.xlsx';
    dataset
    {
        dataitem(ELBSalesAnalysisLine; "ELB Sales Analysis Line")
        {
            RequestFilterFields = "Entry Type", "Document Date", "Source No.";
            column(EntryNo; "Entry No.") { }
            column(EntryType; "Entry Type") { }
            column(ItemNo; "Item No.") { }
            column(ItemDescription; "Item Description") { }
            column(ItemGTIN; Item.GTIN) { }
            column(ItemListPrice; Item."ELB List Price") { DecimalPlaces = 2 : 2; }
            column(ItemUnitCost; Item."Unit Cost") { DecimalPlaces = 2 : 2; }
            column(OnHand; Item.Inventory) { DecimalPlaces = 0 : 2; }
            column(QtyOnSO; Item."Qty. on Sales Order") { DecimalPlaces = 0 : 2; }
            column(QtyOnPO; Item."Qty. on Purch. Order") { DecimalPlaces = 0 : 2; }
            column(Quantity; Quantity) { DecimalPlaces = 0 : 2; }
            column(OriginalQuantity; "Original Quantity") { DecimalPlaces = 0 : 2; }
            column(CalcQuantity; "Calc. Quantity") { DecimalPlaces = 0 : 2; }
            column(Cost; Cost) { }
            column(Price; Price) { }
            column(GrossProfit; "Gross Profit") { }
            column(SalesAmountActual; "Sales Amount (Actual)") { }
            column(Margin; Margin) { }
            column(RetailPrice; "Retail Price") { }
            column(CostAmountActual; "Cost Amount (Actual)") { }
            column(Dim1Code; "Dimension 1 Code") { }
            column(Dim1Desc; DimensionValueDescription[1]) { }
            column(Dim2Code; "Dimension 2 Code") { }
            column(Dim2Desc; DimensionValueDescription[2]) { }
            column(Dim3Code; "Dimension 3 Code") { }
            column(Dim3Desc; DimensionValueDescription[3]) { }
            column(Dim4Code; "Dimension 4 Code") { }
            column(Dim4Desc; DimensionValueDescription[4]) { }
            column(Dim5Code; "Dimension 5 Code") { }
            column(Dim5Desc; DimensionValueDescription[5]) { }
            column(Dim6Code; "Dimension 6 Code") { }
            column(Dim6Desc; DimensionValueDescription[6]) { }
            column(Dim7Code; "Dimension 7 Code") { }
            column(Dim7Desc; DimensionValueDescription[7]) { }
            column(Dim8Code; "Dimension 8 Code") { }
            column(Dim8Desc; DimensionValueDescription[8]) { }
            column(InvoiceNo; "Invoice No.") { }
            column(OrderNo; "Order No.") { }
            column(ReportDate; Today()) { }
            column(DocumentDate; "Document Date") { }
            column(PostingDate; "Posting Date") { }
            column(OrderDate; "Order Date") { }
            column(SourceCity; "Source City") { }
            column(SourceState; "Source State") { }
            column(SourceNo; "Source No.") { }
            column(SourceName; "Source Name") { }
            column(ReferenceNo; "Reference No.") { }
            column(Blocked; Item.Blocked) { }
            column(PurchasingBlocked; Item."Purchasing Blocked") { }
            column(SalesBlocked; Item."Sales Blocked") { }

            trigger OnAfterGetRecord()
            begin
                CalcDimValueDescription();
                CalcItemVariables();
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

    local procedure CalcDimValueDescription()
    var
        DimensionValue: Record "Dimension Value";
    begin
        //Dimension 1 Code
        DimensionValueDescription[1] := '';
        if GeneralLedgerSetup."Shortcut Dimension 1 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 1 Code", ELBSalesAnalysisLine."Dimension 1 Code") then
                DimensionValueDescription[1] := DimensionValue.Name;

        //Dimension 2 Code
        DimensionValueDescription[2] := '';
        if GeneralLedgerSetup."Shortcut Dimension 2 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 2 Code", ELBSalesAnalysisLine."Dimension 2 Code") then
                DimensionValueDescription[2] := DimensionValue.Name;

        //Dimension 3 Code
        DimensionValueDescription[3] := '';
        if GeneralLedgerSetup."Shortcut Dimension 3 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 3 Code", ELBSalesAnalysisLine."Dimension 3 Code") then
                DimensionValueDescription[3] := DimensionValue.Name;

        //Dimension 4 Code
        DimensionValueDescription[4] := '';
        if GeneralLedgerSetup."Shortcut Dimension 4 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 4 Code", ELBSalesAnalysisLine."Dimension 4 Code") then
                DimensionValueDescription[4] := DimensionValue.Name;

        //Dimension 5 Code
        DimensionValueDescription[5] := '';
        if GeneralLedgerSetup."Shortcut Dimension 5 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 5 Code", ELBSalesAnalysisLine."Dimension 5 Code") then
                DimensionValueDescription[5] := DimensionValue.Name;

        //Dimension 6 Code
        DimensionValueDescription[6] := '';
        if GeneralLedgerSetup."Shortcut Dimension 6 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 6 Code", ELBSalesAnalysisLine."Dimension 6 Code") then
                DimensionValueDescription[6] := DimensionValue.Name;

        //Dimension 7 Code
        DimensionValueDescription[7] := '';
        if GeneralLedgerSetup."Shortcut Dimension 7 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 7 Code", ELBSalesAnalysisLine."Dimension 7 Code") then
                DimensionValueDescription[7] := DimensionValue.Name;

        //Dimension 8 Code
        DimensionValueDescription[8] := '';
        if GeneralLedgerSetup."Shortcut Dimension 8 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 8 Code", ELBSalesAnalysisLine."Dimension 8 Code") then
                DimensionValueDescription[8] := DimensionValue.Name;
    end;

    local procedure CalcItemVariables()
    begin
        Clear(Item);
        if not Item.Get(ELBSalesAnalysisLine."Item No.") then exit;
        Item.CalcFields(Inventory, "Qty. on Sales Order", "Qty. on Purch. Order");
        ELBSalesAnalysisLine."Item Description" := Item.Description;
    end;

    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        Item: Record Item;
        DimensionValueDescription: Array[8] of Text[100];
}
