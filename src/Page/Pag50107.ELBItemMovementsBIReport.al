page 50107 "ELB Item Movements BI Report"
{
    ApplicationArea = All;
    Caption = 'ELB Item Movements BI Report';
    PageType = List;
    SourceTable = "ELB Sales Analysis Line";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(EntryNo; Rec."Entry No.") { }
                field(EntryType; Rec."Entry Type") { }
                field(ItemNo; Rec."Item No.") { }
                field(ItemDescription; Rec."Item Description") { }
                field(ItemGTIN; Item.GTIN) { }
                field(ItemListPrice; Item."ELB List Price") { DecimalPlaces = 2 : 2; }
                field(ItemUnitCost; Item."Unit Cost") { DecimalPlaces = 2 : 2; }
                field(OnHand; Item.Inventory) { DecimalPlaces = 0 : 2; }
                field(QtyOnSO; Item."Qty. on Sales Order") { DecimalPlaces = 0 : 2; }
                field(QtyOnPO; Item."Qty. on Purch. Order") { DecimalPlaces = 0 : 2; }
                field(Quantity; Rec.Quantity) { DecimalPlaces = 0 : 2; }
                field(OriginalQuantity; Rec."Original Quantity") { DecimalPlaces = 0 : 2; }
                field(CalcQuantity; Rec."Calc. Quantity") { DecimalPlaces = 0 : 2; }
                field(Cost; Rec.Cost) { }
                field(Price; Rec.Price) { }
                field(GrossProfit; Rec."Gross Profit") { }
                field(SalesAmountActual; Rec."Sales Amount (Actual)") { }
                field(Margin; Rec.Margin) { }
                field(RetailPrice; Rec."Retail Price") { }
                field(CostAmountActual; Rec."Cost Amount (Actual)") { }
                field(Dim1Code; Rec."Dimension 1 Code") { }
                field(Dim1Desc; DimensionValueDescription[1]) { }
                field(Dim2Code; Rec."Dimension 2 Code") { }
                field(Dim2Desc; DimensionValueDescription[2]) { }
                field(Dim3Code; Rec."Dimension 3 Code") { }
                field(Dim3Desc; DimensionValueDescription[3]) { }
                field(Dim4Code; Rec."Dimension 4 Code") { }
                field(Dim4Desc; DimensionValueDescription[4]) { }
                field(Dim5Code; Rec."Dimension 5 Code") { }
                field(Dim5Desc; DimensionValueDescription[5]) { }
                field(Dim6Code; Rec."Dimension 6 Code") { }
                field(Dim6Desc; DimensionValueDescription[6]) { }
                field(Dim7Code; Rec."Dimension 7 Code") { }
                field(Dim7Desc; DimensionValueDescription[7]) { }
                field(Dim8Code; Rec."Dimension 8 Code") { }
                field(Dim8Desc; DimensionValueDescription[8]) { }
                field(InvoiceNo; Rec."Invoice No.") { }
                field(OrderNo; Rec."Order No.") { }
                field(ReportDate; Today()) { }
                field(DocumentDate; Rec."Document Date") { }
                field(PostingDate; Rec."Posting Date") { }
                field(OrderDate; Rec."Order Date") { }
                field(SourceCity; Rec."Source City") { }
                field(SourceState; Rec."Source State") { }
                field(SourceNo; Rec."Source No.") { }
                field(SourceName; Rec."Source Name") { }
                field(ReferenceNo; Rec."Reference No.") { }
                field(Blocked; Item.Blocked) { }
                field(PurchasingBlocked; Item."Purchasing Blocked") { }
                field(SalesBlocked; Item."Sales Blocked") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        GeneralLedgerSetup.Get();
        SearchForDeadAndNewItems();
    end;

    trigger OnAfterGetRecord()
    begin
        CalcDimValueDescription();
        CalcItemVariables();
    end;

    local procedure CalcDimValueDescription()
    var
        DimensionValue: Record "Dimension Value";
    begin
        //Dimension 1 Code
        DimensionValueDescription[1] := '';
        if GeneralLedgerSetup."Shortcut Dimension 1 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 1 Code", Rec."Dimension 1 Code") then
                DimensionValueDescription[1] := DimensionValue.Name;

        //Dimension 2 Code
        DimensionValueDescription[2] := '';
        if GeneralLedgerSetup."Shortcut Dimension 2 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 2 Code", Rec."Dimension 2 Code") then
                DimensionValueDescription[2] := DimensionValue.Name;

        //Dimension 3 Code
        DimensionValueDescription[3] := '';
        if GeneralLedgerSetup."Shortcut Dimension 3 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 3 Code", Rec."Dimension 3 Code") then
                DimensionValueDescription[3] := DimensionValue.Name;

        //Dimension 4 Code
        DimensionValueDescription[4] := '';
        if GeneralLedgerSetup."Shortcut Dimension 4 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 4 Code", Rec."Dimension 4 Code") then
                DimensionValueDescription[4] := DimensionValue.Name;

        //Dimension 5 Code
        DimensionValueDescription[5] := '';
        if GeneralLedgerSetup."Shortcut Dimension 5 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 5 Code", Rec."Dimension 5 Code") then
                DimensionValueDescription[5] := DimensionValue.Name;

        //Dimension 6 Code
        DimensionValueDescription[6] := '';
        if GeneralLedgerSetup."Shortcut Dimension 6 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 6 Code", Rec."Dimension 6 Code") then
                DimensionValueDescription[6] := DimensionValue.Name;

        //Dimension 7 Code
        DimensionValueDescription[7] := '';
        if GeneralLedgerSetup."Shortcut Dimension 7 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 7 Code", Rec."Dimension 7 Code") then
                DimensionValueDescription[7] := DimensionValue.Name;

        //Dimension 8 Code
        DimensionValueDescription[8] := '';
        if GeneralLedgerSetup."Shortcut Dimension 8 Code" <> '' then
            if DimensionValue.Get(GeneralLedgerSetup."Shortcut Dimension 8 Code", Rec."Dimension 8 Code") then
                DimensionValueDescription[8] := DimensionValue.Name;
    end;

    local procedure CalcItemVariables()
    begin
        Clear(Item);
        if not Item.Get(Rec."Item No.") then exit;
        Item.CalcFields(Inventory, "Qty. on Sales Order", "Qty. on Purch. Order");
        Rec."Item Description" := Item.Description;
    end;

    local procedure SearchForDeadAndNewItems()
    var
        Item: Record Item;
        ItemLedgerEntry: Record "Item Ledger Entry";
        SAL: Record "ELB Sales Analysis Line";
    begin
        if Item.FindSet() then
            repeat
                ItemLedgerEntry.SetCurrentKey("Entry Type", "Item No.", "Variant Code", "Source Type", "Source No.", "Posting Date");
                ItemLedgerEntry.SetRange("Item No.", Item."No.");
                ItemLedgerEntry.SetRange("Entry Type", ItemLedgerEntry."Entry Type"::Sale);
                if ItemLedgerEntry.IsEmpty then begin
                    SAL.SetCurrentKey("Entry type", "Item No.");
                    SAL.SetRange("Entry Type", SAL."Entry Type"::Sales);
                    SAL.SetRange("Item No.", Item."No.");
                    if SAL.IsEmpty then
                        AddSourceLine(Item."No.");
                end;
            until Item.Next() = 0;
    end;

    local procedure AddSourceLine(ItemNo: Code[20])
    begin
        GlobalEntryNo += 1;

        Rec."Entry No." := GlobalEntryNo;
        Rec."Entry Type" := Rec."Entry Type"::Sales;
        Rec."Item No." := ItemNo;
        Rec.Insert();
    end;

    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        Item: Record Item;
        DimensionValueDescription: Array[8] of Text[100];
        GlobalEntryNo: Integer;
}

