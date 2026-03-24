pageextension 50104 "ELB Sales Order" extends "Sales Order" //42
{
    layout
    {
        addafter(Status)
        {
            field("ELB Delete After Posting"; Rec."ELB Delete After Posting")
            {
                ApplicationArea = All;
            }
            field(ELBIsVOCState; GlobalIsVOCState)
            {
                Caption = 'ELB Is VOC State';
                ApplicationArea = All;
                Editable = false;
            }
        }
    }
    actions
    {
        addafter("Print Confirmation")
        {
            action(ELBLabel1375X0675)
            {
                Caption = 'ELB Print Labels';
                Image = Print;
                ApplicationArea = All;

                trigger OnAction()
                var
                    Item: Record Item;
                    SalesLine: Record "Sales Line";
                    TmpSalesLine: Record "Sales Line" temporary;
                    TmpSalesLineSorted: Record "Sales Line" temporary;
                    WarehouseClass: Record "Warehouse Class";
                    TmpWarehouseClass: Record "Warehouse Class" temporary;
                    ELBItemLabelBuffer: Record "ELB Item Label Buffer";
                    PageELBBarcodeItemPrinting: Page "ELB Barcode Item Printing";
                    i: Integer;
                begin
                    SalesLine.SetRange("Document No.", Rec."No.");
                    SalesLine.SetRange("Document Type", Rec."Document Type");
                    SalesLine.SetFilter("Qty. to Ship", '>0');
                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                    SalesLine.SetRange("ELB Print Label", true);
                    SalesLine.SetFilter("Item Reference No.", '<>%1', '');

                    if not SalesLine.FindSet() then
                        Error('Nothing to print! ');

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
                                TmpSalesLineSorted := TmpSalesLine;
                                TmpSalesLineSorted."Line No." := i;
                                TmpSalesLineSorted.Insert();

                                i += 1;
                            until TmpSalesLine.Next() = 0;
                        until TmpWarehouseClass.Next() = 0;

                    TmpSalesLine.SetRange("ELB Warehouse Class Code", '');
                    if TmpSalesLine.FindSet() then
                        repeat
                            TmpSalesLineSorted := TmpSalesLine;
                            TmpSalesLineSorted."Line No." := i;
                            TmpSalesLineSorted.Insert();

                            i += 1;
                        until TmpSalesLine.Next() = 0;

                    if TmpSalesLineSorted.FindSet() then
                        repeat
                            ELBItemLabelBuffer."Entry No." := TmpSalesLineSorted."Line No.";
                            ELBItemLabelBuffer.Validate("Item No.", TmpSalesLineSorted."No.");
                            ELBItemLabelBuffer."Description 1" := '';
                            if Item.Get(TmpSalesLineSorted."No.") then
                                ELBItemLabelBuffer."Description 1" := Item."Description 2";
                            ELBItemLabelBuffer.Validate("Unit of Measure", TmpSalesLineSorted."Unit of Measure Code");
                            ELBItemLabelBuffer.Validate("No. Of Copies", TmpSalesLineSorted."Qty. to Ship");
                            ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::CustomerPriceGroup);
                            ELBItemLabelBuffer.Validate("Reference No.", TmpSalesLineSorted."Customer Price Group");
                            if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Customer);
                                ELBItemLabelBuffer.Validate("Reference No.", TmpSalesLineSorted."Sell-to Customer No.");
                                if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                    ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Manufacturer);
                                    if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                        ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Custom);
                                        ELBItemLabelBuffer."Label 1" := TmpSalesLineSorted."Item Reference No.";
                                    end;
                                end;
                            end;
                            ELBItemLabelBuffer.Insert();
                            PageELBBarcodeItemPrinting.AddNewPrintedLine(ELBItemLabelBuffer);
                        until TmpSalesLineSorted.Next() = 0;

                    PageELBBarcodeItemPrinting.SetPrintAllVisible();
                    PageELBBarcodeItemPrinting.SetSourceDocument(Rec."No.", Rec."Sell-to Customer Name");
                    PageELBBarcodeItemPrinting.Run();
                end;
            }
            action(ELBLabel4x6)
            {
                Caption = 'ELB Print Labels 4x6';
                Image = Print;
                ApplicationArea = All;

                trigger OnAction()
                var
                    Item: Record Item;
                    SalesLine: Record "Sales Line";
                    TmpSalesLine: Record "Sales Line" temporary;
                    TmpSalesLineSorted: Record "Sales Line" temporary;
                    WarehouseClass: Record "Warehouse Class";
                    TmpWarehouseClass: Record "Warehouse Class" temporary;
                    ELBItemLabelBuffer: Record "ELB Item Label Buffer";
                    PageELBBarcodeItemPrinting: Page "ELB Barcode Item Printing";
                    i: Integer;
                begin
                    SalesLine.SetRange("Document No.", Rec."No.");
                    SalesLine.SetRange("Document Type", Rec."Document Type");
                    SalesLine.SetFilter("Qty. to Ship", '>0');
                    SalesLine.SetRange(Type, SalesLine.Type::Item);
                    // SalesLine.SetRange("ELB Print Label", true);
                    SalesLine.SetFilter("Item Reference No.", '<>%1', '');

                    if not SalesLine.FindSet() then
                        Error('Nothing to print! ');

                    repeat
                        TmpSalesLine := SalesLine;
                        TmpSalesLine."Qty. to Ship" := ELBConvertItemQuantityTOCS(SalesLine."No.", SalesLine."Qty. to Ship", SalesLine."Unit of Measure Code");
                        TmpSalesLine."Unit of Measure Code" := 'CS';
                        if TmpSalesLine."Qty. to Ship" > 0 then begin
                            TmpSalesLine.Insert();

                            if SalesLine."ELB Warehouse Class Code" <> '' then
                                if not TmpWarehouseClass.Get(SalesLine."ELB Warehouse Class Code") then begin
                                    WarehouseClass.Get(SalesLine."ELB Warehouse Class Code");
                                    TmpWarehouseClass := WarehouseClass;
                                    TmpWarehouseClass.Insert();
                                end;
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
                                TmpSalesLineSorted := TmpSalesLine;
                                TmpSalesLineSorted."Line No." := i;
                                TmpSalesLineSorted.Insert();

                                i += 1;
                            until TmpSalesLine.Next() = 0;
                        until TmpWarehouseClass.Next() = 0;

                    TmpSalesLine.SetRange("ELB Warehouse Class Code", '');
                    if TmpSalesLine.FindSet() then
                        repeat
                            TmpSalesLineSorted := TmpSalesLine;
                            TmpSalesLineSorted."Line No." := i;
                            TmpSalesLineSorted.Insert();

                            i += 1;
                        until TmpSalesLine.Next() = 0;

                    if TmpSalesLineSorted.FindSet() then
                        repeat
                            ELBItemLabelBuffer."Entry No." := TmpSalesLineSorted."Line No.";
                            ELBItemLabelBuffer.Validate("Item No.", TmpSalesLineSorted."No.");
                            ELBItemLabelBuffer."Description 1" := '';
                            if Item.Get(TmpSalesLineSorted."No.") then
                                ELBItemLabelBuffer."Description 1" := Item."Description 2";
                            ELBItemLabelBuffer.Validate("Unit of Measure", TmpSalesLineSorted."Unit of Measure Code");
                            ELBItemLabelBuffer.Validate("No. Of Copies", TmpSalesLineSorted."Qty. to Ship");
                            ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::CustomerPriceGroup);
                            ELBItemLabelBuffer.Validate("Reference No.", TmpSalesLineSorted."Customer Price Group");
                            if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Customer);
                                ELBItemLabelBuffer.Validate("Reference No.", TmpSalesLineSorted."Sell-to Customer No.");
                                if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                    ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Manufacturer);
                                    if ELBItemLabelBuffer."Label 1" <> TmpSalesLineSorted."Item Reference No." then begin
                                        ELBItemLabelBuffer.Validate("Reference Type", ELBItemLabelBuffer."Reference Type"::Custom);
                                        ELBItemLabelBuffer."Label 1" := TmpSalesLineSorted."Item Reference No.";
                                    end;
                                end;
                            end;
                            ELBItemLabelBuffer.Insert();
                            PageELBBarcodeItemPrinting.AddNewPrintedLine(ELBItemLabelBuffer);
                        until TmpSalesLineSorted.Next() = 0;

                    PageELBBarcodeItemPrinting.SetPrintAllVisible();
                    PageELBBarcodeItemPrinting.SetSourceDocument(Rec."No.", Rec."Sell-to Customer Name");
                    PageELBBarcodeItemPrinting.SetLabelSize(Enum::"ELB Label Size"::Label4x6);
                    PageELBBarcodeItemPrinting.Run();
                end;
            }

            action(ELBRefresh)
            {
                Caption = 'ELB Refresh';
                Image = RefreshLines;
                ApplicationArea = All;

                trigger OnAction()
                var
                    SalesLine: Record "Sales Line";
                begin
                    SalesLine.SetRange("Document Type", Rec."Document Type");
                    SalesLine.SetRange("Document No.", Rec."No.");
                    if SalesLine.FindSet() then
                        repeat
                            SalesLine.Validate("No.");
                            SalesLine.Modify();
                        until SalesLine.Next() = 0;

                    CurrPage.Update(false);
                end;
            }
        }
        addafter("ProformaInvoice_Promoted")
        {
            actionref(ELBLabel1375X0675_Promoted; ELBLabel1375X0675) { }
            actionref(ELBLabel4x6_Promoted; ELBLabel4x6) { }
            actionref(ELBRefresh_Promoted; ELBRefresh) { }
        }
        addbefore("Co&mments")
        {
            action(ELBVOCItemSubstitution)
            {
                Caption = 'ELB VOC Item Substitution';
                Image = ItemSubstitution;
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ELBReplaceLineItemsBySubstitutionsIfVOCState();
                end;
            }
        }

        addbefore("Co&mments_Promoted")
        {
            actionref(ELVOCBItemSubstitution_Promoted; ELBVOCItemSubstitution) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ELBCalcIsVOCState();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        ELBCalcIsVOCState();
    end;

    local procedure ELBCalcIsVOCState()
    var
        ELBGeneralSetup: Record "ELB General Setup";
        TempSalesHeader: Record "Sales Header" temporary;
    begin
        if not TempSalesHeader.IsTemporary() then
            Error('');

        GlobalIsVOCState := false;
        if Rec."Ship-to County" = '' then exit;

        ELBGeneralSetup.Get();
        if ELBGeneralSetup."VOC State Filter" = '' then exit;

        TempSalesHeader := Rec;
        TempSalesHeader.Insert();

        TempSalesHeader.SetFilter("Ship-to County", ELBGeneralSetup."VOC State Filter");
        GlobalIsVOCState := not TempSalesHeader.IsEmpty();
    end;

    local procedure ELBReplaceLineItemsBySubstitutionsIfVOCState()
    var
        ItemSubstitution: Record "Item Substitution";
        SubstitutionCondition: Record "Substitution Condition";
        SalesLine: Record "Sales Line";
        ModifiedLines: Integer;
        CannotBeReplacedLines: Integer;
        ResultText: Text;
        VOCType: Enum "ELB VOC Sub. Item Type";
        VOCLbl: Label 'VOC';
        NotVOCLbl: Label 'Not VOC';
        LblReplacedItems: Label 'Modified lines: %1. \', Comment = '%1 = Number of modified lines';
        LblCannnotBeReplacedItems: Label 'Cannot be substituted line items: %1', Comment = '%1 = Number of lines that cannot be substituted';
        LblNothingToSubstitute: Label 'Nothing to substitute!';
        LblIsNotVOCState: Label 'Ship-to State is not the VOC state!';
        LblItemSubstitution: Label 'ELB Item Substitution: \';
    begin
        ELBCalcIsVOCState();
        Rec.TestField(Status, Rec.Status::Open);

        SalesLine.SetRange("Document Type", Rec."Document Type");
        SalesLine.SetRange("Document No.", Rec."No.");
        if SalesLine.FindSet() then
            repeat
                if SalesLine.Type = SalesLine.Type::Item then begin
                    ItemSubstitution.SetRange("No.", SalesLine."No.");
                    ItemSubstitution.SetRange("Variant Code", SalesLine."Variant Code");
                    ItemSubstitution.SetRange(Type, ItemSubstitution.Type::Item);
                    ItemSubstitution.SetFilter("Substitute No.", '<>%1', '');

                    if ItemSubstitution.FindSet() then
                        repeat
                            VOCType := VOCType::All;

                            SubstitutionCondition.SetRange("No.", ItemSubstitution."No.");
                            SubstitutionCondition.SetRange("Variant Code", ItemSubstitution."Variant Code");
                            SubstitutionCondition.SetRange("Substitute No.", ItemSubstitution."Substitute No.");
                            SubstitutionCondition.SetRange("Substitute Variant Code", ItemSubstitution."Substitute Variant Code");
                            SubstitutionCondition.SetRange(Condition, VOCLbl);
                            if SubstitutionCondition.FindFirst() then
                                VOCType := VOCType::VOC
                            else begin
                                SubstitutionCondition.SetRange(Condition, NotVOCLbl);
                                if SubstitutionCondition.FindFirst() then
                                    VOCType := VOCType::NotVOC;
                            end;
                        until (ItemSubstitution.Next() = 0) or (VOCType <> VOCType::All);

                    if not ItemSubstitution.IsEmpty() then
                        if (VOCType = VOCType::VOC) and GlobalIsVOCState then begin
                            SalesLine.Validate("No.", ItemSubstitution."Substitute No.");
                            SalesLine.Modify(true);
                            ModifiedLines += 1;
                        end else if (VOCType = VOCType::NotVOC) and not GlobalIsVOCState then begin
                            SalesLine.Validate("No.", ItemSubstitution."Substitute No.");
                            SalesLine.Modify(true);
                            ModifiedLines += 1;
                        end else
                            CannotBeReplacedLines += 1;
                end;
            until SalesLine.Next() = 0;

        CurrPage.Update(false);

        if ModifiedLines > 0 then
            ResultText := StrSubstNo(LblReplacedItems, ModifiedLines);

        if CannotBeReplacedLines > 0 then
            ResultText += StrSubstNo(LblCannnotBeReplacedItems, CannotBeReplacedLines);

        if ResultText = '' then
            ResultText := LblNothingToSubstitute;

        Message(LblItemSubstitution + ResultText);
    end;

    local procedure ELBConvertItemQuantityTOCS(ItemNo: Code[20]; ItemQty: Decimal; UnitOfMeasure: Code[10]) ItemQtyCS: Decimal
    var
        ItemUoM: Record "Item Unit of Measure";
        ItemQtyBase: Decimal;
        ItemQtyCSBase: Decimal;
    begin
        if not ItemUoM.Get(ItemNo, UnitOfMeasure) then exit;
        ItemQtyBase := ItemUoM."Qty. per Unit of Measure";

        if not ItemUoM.Get(ItemNo, 'CS') then exit;
        ItemQtyCSBase := ItemUoM."Qty. per Unit of Measure";

        ItemQtyCS := ItemQty * ItemQtyBase div ItemQtyCSBase;
    end;

    var
        GlobalIsVOCState: Boolean;
}
