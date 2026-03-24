report 50108 "ELB Export Sales Analysis CSV"
{
    ApplicationArea = All;
    Caption = 'ELB Sales Analysis Report CSV';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;

    dataset
    {
        dataitem(ELBSalesAnalysisLine; "ELB Sales Analysis Line")
        {
            RequestFilterFields = "Entry Type", "Document Date", "Source No.";
            trigger OnAfterGetRecord()
            var
                myInt: Integer;
            begin
                ExportDataToCSV();
                CurrReport.Break();
            end;
        }
    }

    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        Item: Record Item;
        DimensionValueDescription: Array[8] of Text[100];

    trigger OnPreReport()
    begin
        GeneralLedgerSetup.Get();
    end;

    local procedure ExportDataToCSV()
    var
        Item: Record Item;
        PriceListHeader: Record "Price List Header";
        DimensionValue: Record "Dimension Value";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        FileName: Text;
        TxtBuilder: TextBuilder;
        ItemUnitCost: Decimal;
        ELBListPrice: Decimal;
        ItemBlocked: Boolean;
        CustomerGroupDesc: Text[100];
        BarcodeReferenceNo: Code[50];
    begin
        FileName := 'ELBExportSalesAnalysis_' + Format(CurrentDateTime) + '.csv';
        TxtBuilder.AppendLine('EntryNo'
                      + ',' + 'EntryType'
                      + ',' + 'ItemNo'
                      + ',' + 'ItemDescription'
                      + ',' + 'ItemGTIN'
                      + ',' + 'ItemListPrice'
                      + ',' + 'ItemUnitCost'
                      + ',' + 'OnHand'
                      + ',' + 'QtyOnSO'
                      + ',' + 'QtyOnPO'
                      + ',' + 'Quantity'
                      + ',' + 'OriginalQuantity'
                      + ',' + 'CalcQuantity'
                      + ',' + 'Cost'
                      + ',' + 'Price'
                      + ',' + 'GrossProfit'
                      + ',' + 'SalesAmountActual'
                      + ',' + 'Margin'
                      + ',' + 'RetailPrice'
                      + ',' + 'CostAmountActual'
                      + ',' + 'Dim1Code'
                      + ',' + 'Dim1Desc'
                      + ',' + 'Dim2Code'
                      + ',' + 'Dim2Desc'
                      + ',' + 'Dim3Code'
                      + ',' + 'Dim3Desc'
                      + ',' + 'Dim4Code'
                      + ',' + 'Dim4Desc'
                      + ',' + 'Dim5Code'
                      + ',' + 'Dim5Desc'
                      + ',' + 'Dim6Code'
                      + ',' + 'Dim6Desc'
                      + ',' + 'Dim7Code'
                      + ',' + 'Dim7Desc'
                      + ',' + 'Dim8Code'
                      + ',' + 'Dim8Desc'
                      + ',' + 'InvoiceNo'
                      + ',' + 'OrderNo'
                      + ',' + 'ReportDate'
                      + ',' + 'DocumentDate'
                      + ',' + 'PostingDate'
                      + ',' + 'OrderDate'
                      + ',' + 'SourceCity'
                      + ',' + 'SourceState'
                      + ',' + 'SourceNo'
                      + ',' + 'SourceName'
                      + ',' + 'ReferenceNo'
                      + ',' + 'Blocked'
                      + ',' + 'PurchasingBlocked'
                      + ',' + 'SalesBlocked');

        SalesAnalysisLine.Reset();
        SalesAnalysisLine.CopyFilters(ELBSalesAnalysisLine);

        if SalesAnalysisLine.FindSet() then
            repeat
                CalcDimValueDescription(SalesAnalysisLine);
                CalcItemVariables(SalesAnalysisLine);

                TxtBuilder.AppendLine(AddDoubleQuotes(format(SalesAnalysisLine."Entry No."))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Entry Type"))
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Item No.")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Item Description")
                              + ',' + AddDoubleQuotes(Item.GTIN)
                              + ',' + AddDoubleQuotes(format(Item."ELB List Price", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(Item.Inventory, 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(Item."Unit Cost", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(Item."Qty. on Sales Order", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(Item."Qty. on Purch. Order", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine.Quantity, 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Original Quantity", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Calc. Quantity", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine.Cost, 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine.Price, 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Gross Profit", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Sales Amount (Actual)", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine.Margin, 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Retail Price", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Cost Amount (Actual)", 0, '<Sign><Integer><Decimals>'))
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 1 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[1])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 2 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[2])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 3 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[3])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 4 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[4])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 5 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[5])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 6 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[6])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 7 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[7])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Dimension 8 Code")
                              + ',' + AddDoubleQuotes(DimensionValueDescription[8])
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Invoice No.")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Order No.")
                              + ',' + AddDoubleQuotes(format(Today(), 0, '<Month,2>/<Day,2>/<Year4>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Document Date", 0, '<Month,2>/<Day,2>/<Year4>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Posting Date", 0, '<Month,2>/<Day,2>/<Year4>'))
                              + ',' + AddDoubleQuotes(format(SalesAnalysisLine."Order Date", 0, '<Month,2>/<Day,2>/<Year4>'))
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Source City")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Source State")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Source No.")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Source Name")
                              + ',' + AddDoubleQuotes(SalesAnalysisLine."Reference No.")
                              + ',' + AddDoubleQuotes(format(Item.Blocked))
                              + ',' + AddDoubleQuotes(format(Item."Purchasing Blocked"))
                              + ',' + AddDoubleQuotes(format(Item."Sales Blocked")));
            until SalesAnalysisLine.Next() = 0;

        TempBlob.CreateOutStream(OutS);
        OutS.WriteText(TxtBuilder.ToText());
        TempBlob.CreateInStream(InS);
        DownloadFromStream(InS, '', '', '', FileName);
    end;

    local procedure AddDoubleQuotes(FieldValue: Text): Text
    begin
        exit('"' + FieldValue + '"');
    end;

    local procedure CalcDimValueDescription(SalesAnalysisLine: Record "ELB Sales Analysis Line")
    var
        DimensionValue: Record "Dimension Value";
    begin
        Clear(DimensionValueDescription);

        //Dimension 1 Code
        DimensionValueDescription[1] := '';
        if GeneralLedgerSetup."Shortcut Dimension 1 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 1 Code", SalesAnalysisLine."Dimension 1 Code") then
                DimensionValueDescription[1] := DimensionValue.Name;

        //Dimension 2 Code
        DimensionValueDescription[2] := '';
        if GeneralLedgerSetup."Shortcut Dimension 2 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 2 Code", SalesAnalysisLine."Dimension 2 Code") then
                DimensionValueDescription[2] := DimensionValue.Name;

        //Dimension 3 Code
        DimensionValueDescription[3] := '';
        if GeneralLedgerSetup."Shortcut Dimension 3 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 3 Code", SalesAnalysisLine."Dimension 3 Code") then
                DimensionValueDescription[3] := DimensionValue.Name;

        //Dimension 4 Code
        DimensionValueDescription[4] := '';
        if GeneralLedgerSetup."Shortcut Dimension 4 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 4 Code", SalesAnalysisLine."Dimension 4 Code") then
                DimensionValueDescription[4] := DimensionValue.Name;

        //Dimension 5 Code
        DimensionValueDescription[5] := '';
        if GeneralLedgerSetup."Shortcut Dimension 5 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 5 Code", SalesAnalysisLine."Dimension 5 Code") then
                DimensionValueDescription[5] := DimensionValue.Name;

        //Dimension 6 Code
        DimensionValueDescription[6] := '';
        if GeneralLedgerSetup."Shortcut Dimension 6 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 6 Code", SalesAnalysisLine."Dimension 6 Code") then
                DimensionValueDescription[6] := DimensionValue.Name;

        //Dimension 7 Code
        DimensionValueDescription[7] := '';
        if GeneralLedgerSetup."Shortcut Dimension 7 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 7 Code", SalesAnalysisLine."Dimension 7 Code") then
                DimensionValueDescription[7] := DimensionValue.Name;

        //Dimension 8 Code
        DimensionValueDescription[8] := '';
        if GeneralLedgerSetup."Shortcut Dimension 8 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 8 Code", SalesAnalysisLine."Dimension 8 Code") then
                DimensionValueDescription[8] := DimensionValue.Name;
    end;

    local procedure CalcItemVariables(SalesAnalysisLine: Record "ELB Sales Analysis Line")
    begin
        Clear(Item);
        if not Item.Get(SalesAnalysisLine."Item No.") then exit;
        Item.CalcFields(Inventory, "Qty. on Sales Order", "Qty. on Purch. Order");
        SalesAnalysisLine."Item Description" := Item.Description;
    end;
}
