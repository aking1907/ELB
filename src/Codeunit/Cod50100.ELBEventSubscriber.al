codeunit 50100 "ELB Event Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnBeforeInsertEvent, '', false, false)]
    local procedure SalesHeader_OnBeforeInsertEvent(var Rec: Record "Sales Header")
    begin
        if Rec.IsTemporary then exit;
        if Rec."Document Type" <> Rec."Document Type"::Order then exit;
        if Rec."External Document No." = '' then
            Rec."External Document No." := Rec.GetShopifyDocumentNo();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnBeforeModifyEvent, '', false, false)]
    local procedure SalesHeader_OnBeforeModifyEvent(var Rec: Record "Sales Header"; xRec: Record "Sales Header")
    begin
        if Rec.IsTemporary then exit;
        if Rec."Document Type" <> Rec."Document Type"::Order then exit;

        if Rec."External Document No." = '' then
            Rec."External Document No." := Rec.GetShopifyDocumentNo();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterUpdateItemReference, '', false, false)]
    local procedure SalesLine_OnAfterUpdateItemReference(var SalesLine: Record "Sales Line")
    begin
        if SalesLine.IsTemporary then exit;

        SalesLine.ELBSalesLineUpdateReference();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnBeforeModifyEvent, '', false, false)]
    local procedure SalesLine_OnBeforeModifyEvent(var Rec: Record "Sales Line")
    begin
        if Rec.IsTemporary then exit;
        if (Rec."Item Reference No." <> '') then exit;

        Rec.ELBSalesLineUpdateReference();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, "No.", false, false)]
    local procedure SalesLine_OnAfterValidateNo(var Rec: Record "Sales Line"; xRec: Record "Sales Line")
    var
        Item: Record Item;
    begin
        if Rec.IsTemporary then exit;

        Rec."ELB Warehouse Class Code" := '';
        if Rec.Type = Rec.Type::Item then begin
            if Item.Get(Rec."No.") then
                Rec."ELB Warehouse Class Code" := Item."Warehouse Class Code";
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnBeforeValidateEvent, "Unit of Measure Code", false, false)]
    local procedure SalesLine_OnBeforeValidateUoMCode(var Rec: Record "Sales Line"; xRec: Record "Sales Line")
    begin
        if Rec.IsTemporary then exit;

        Rec."ELB Retail Price" := 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnAfterValidateEvent, "Unit of Measure Code", false, false)]
    local procedure SalesLine_OnAfterValidateUoMCode(var Rec: Record "Sales Line"; xRec: Record "Sales Line")
    begin
        if Rec.IsTemporary then exit;
        Rec.ELBSalesLineUpdateReference();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales Line - Price", OnAfterSetPrice, '', false, false)]
    local procedure SalesLinePrice_OnAfterSetPrice(var SalesLine: Record "Sales Line"; PriceListLine: Record "Price List Line"; AmountType: Enum "Price Amount Type"; var SalesHeader: Record "Sales Header")
    var
        Item: Record Item;
    begin
        if SalesLine."ELB Retail Price" <> 0 then exit;
        if SalesLine.Type <> SalesLine.Type::Item then exit;
        if not Item.Get(SalesLine."No.") then exit;

        SalesLine."ELB Retail Price" := PriceListLine."ELB Retail Price";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Reference Management", OnBeforeValidateSalesReferenceNo, '', false, false)]
    local procedure ItemReferenceManagement_OnBeforeValidateSalesReferenceNo(var SalesLine: Record "Sales Line"; ItemReference: Record "Item Reference"; SearchItem: Boolean; CurrentFieldNo: Integer; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Reference Management", OnBeforeSalesReferenceNoLookUp, '', false, false)]
    local procedure ItemReferenceManagement_OnBeforeSalesReferenceNoLookUp(var SalesLine: Record "Sales Line"; SalesHeader: Record "Sales Header"; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    //Process Back Orders
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", OnAfterReleaseSalesDoc, '', false, false)]
    local procedure CodeunitReleaseSalesDocument_OnAfterReleaseSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; var LinesWereModified: Boolean; SkipWhseRequestOperations: Boolean)
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if SalesHeader.IsTemporary then exit;
        if PreviewMode then exit;

        SalesAnalysisLine.UpsertLine(SalesHeader);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post (Yes/No)", OnBeforeOnRun, '', false, false)]
    local procedure CodeunitSalesPostYesNo_OnBeforeOnRun(var SalesHeader: Record "Sales Header")
    var
        ELBGeneraalSetup: Record "ELB General Setup";
        PostingDateLbl: Label 'The document Posting Date is not equal to today''s date. Do you want to overwrite it and continue posting?';
    begin
        ELBGeneraalSetup.Get();
        if ELBGeneraalSetup."Overwrite Sales Posting Date" then begin
            if SalesHeader."Posting Date" <> Today() then begin
                if GuiAllowed then
                    if not Confirm(PostingDateLbl, true) then
                        Error('');

                SalesHeader.Validate("Posting Date", Today());
                SalesHeader.Validate("Document Date", Today());
                SalesHeader.Modify(true);
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnBeforePostSalesDoc, '', false, false)]
    local procedure CodeunitSalesPost_OnBeforePostSalesDoc(var SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; PreviewMode: Boolean; var HideProgressWindow: Boolean; var IsHandled: Boolean; var CalledBy: Integer)
    var
        SalesLine: Record "Sales Line";
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if SalesHeader.IsTemporary then exit;
        if CommitIsSuppressed or PreviewMode then exit;

        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then exit;
        if not SalesHeader."ELB Delete After Posting" then exit;

        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if SalesLine.FindSet() then
            repeat
                SalesAnalysisLine.UpsertLine(SalesHeader);

                if (SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped") < SalesLine.Quantity then begin
                    if SalesHeader.Status = SalesHeader.Status::Released then begin
                        SalesHeader.Status := SalesHeader.Status::Open;
                        SalesHeader.Modify();

                        SalesLine.Validate(Quantity, SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped");
                        SalesLine.Modify();

                        SalesHeader.Status := SalesHeader.Status::Released;
                        SalesHeader.Modify();
                    end else begin
                        SalesLine.Validate(Quantity, SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped");
                        SalesLine.Modify();
                    end;
                end else
                    if (SalesLine."Qty. to Invoice" + SalesLine."Quantity Invoiced") <> (SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped") then begin
                        if SalesHeader.Status = SalesHeader.Status::Released then begin
                            SalesHeader.Status := SalesHeader.Status::Open;
                            SalesHeader.Modify();

                            SalesLine.Validate("Qty. to Invoice", SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped" - SalesLine."Quantity Invoiced");
                            SalesLine.Modify();

                            SalesHeader.Status := SalesHeader.Status::Released;
                            SalesHeader.Modify();
                        end else begin
                            SalesLine.Validate("Qty. to Invoice", SalesLine."Qty. to Ship" + SalesLine."Quantity Shipped" - SalesLine."Quantity Invoiced");
                            SalesLine.Modify();
                        end;
                    end;
            until SalesLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnAfterPostSalesDoc, '', false, false)]
    local procedure CodeunitSalesPost_OnAfterPostSalesDoc(var SalesHeader: Record "Sales Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        SalesShptHdrNo: Code[20]; RetRcpHdrNo: Code[20]; SalesInvHdrNo: Code[20]; SalesCrMemoHdrNo: Code[20]; CommitIsSuppressed: Boolean; InvtPickPutaway: Boolean;
        var CustLedgerEntry: Record "Cust. Ledger Entry"; WhseShip: Boolean; WhseReceiv: Boolean; PreviewMode: Boolean)
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if SalesHeader.IsTemporary then exit;
        if CommitIsSuppressed or PreviewMode then exit;

        SalesAnalysisLine.UpdateLineAfterSalesPost(SalesInvHdrNo, SalesShptHdrNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Value Entry", OnAfterInsertEvent, '', false, false)]
    local procedure ValueEntry_OnAfterInsertEvent(var Rec: Record "Value Entry")
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if Rec.IsTemporary then exit;

        SalesAnalysisLine.RecalculateProfit(Rec."Item Ledger Entry No.");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", OnAfterReleasePurchaseDoc, '', false, false)]
    local procedure CodeunitReleasePurchaseDocument_OnAfterReleasePurchaseDoc(var PurchaseHeader: Record "Purchase Header"; PreviewMode: Boolean; var LinesWereModified: Boolean; SkipWhseRequestOperations: Boolean)
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if PurchaseHeader.IsTemporary then exit;
        if PreviewMode then exit;

        SalesAnalysisLine.UpsertLine(PurchaseHeader);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post (Yes/No)", OnBeforeOnRun, '', false, false)]
    local procedure CodeunitPurchPostYesNo_OnBeforeOnRun(var PurchaseHeader: Record "Purchase Header")
    var
        ELBGeneraalSetup: Record "ELB General Setup";
        PostingDateLbl: Label 'The document Posting Date is not equal to today''s date. Do you want to overwrite it and continue posting?';
    begin
        ELBGeneraalSetup.Get();
        if ELBGeneraalSetup."Overwrite Purch. Posting Date" then begin
            if PurchaseHeader."Posting Date" <> Today() then begin
                if GuiAllowed then
                    if not Confirm(PostingDateLbl, true) then
                        Error('');

                PurchaseHeader.Validate("Posting Date", Today());
                PurchaseHeader.Validate("Document Date", Today());
                PurchaseHeader.Modify(true);
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", OnAfterPostPurchaseDoc, '', false, false)]
    local procedure CodeunitPurchPost_OnAfterPostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; PurchRcpHdrNo: Code[20]; RetShptHdrNo: Code[20]; PurchInvHdrNo: Code[20]; PurchCrMemoHdrNo: Code[20]; CommitIsSupressed: Boolean)
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
    begin
        if PurchaseHeader.IsTemporary then exit;
        if CommitIsSupressed then exit;

        SalesAnalysisLine.UpdateLineAfterPurchPost(PurchInvHdrNo, PurchRcpHdrNo);
    end;

    //Update Posted Sales Invoice
    [EventSubscriber(ObjectType::Page, Page::"Posted Sales Inv. - Update", OnAfterRecordChanged, '', false, false)]
    local procedure SalesInvHeaderEdit_OnAfterRecordChanged(var SalesInvoiceHeader: Record "Sales Invoice Header"; xSalesInvoiceHeader: Record "Sales Invoice Header"; var IsChanged: Boolean)
    begin
        IsChanged := IsChanged or (SalesInvoiceHeader."Shipping Agent Code" <> xSalesInvoiceHeader."Shipping Agent Code") or
          (SalesInvoiceHeader."Package Tracking No." <> xSalesInvoiceHeader."Package Tracking No.");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales Inv. Header - Edit", OnOnRunOnBeforeTestFieldNo, '', false, false)]
    local procedure SalesInvHeaderEdit_OnOnRunOnBeforeTestFieldNo(var SalesInvoiceHeader: Record "Sales Invoice Header"; SalesInvoiceHeaderRec: Record "Sales Invoice Header")
    begin
        SalesInvoiceHeader."Shipping Agent Code" := SalesInvoiceHeaderRec."Shipping Agent Code";
        SalesInvoiceHeader."Package Tracking No." := SalesInvoiceHeaderRec."Package Tracking No.";
    end;

    //Purchase Line
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", OnAfterValidateEvent, "No.", false, false)]
    local procedure PurchaseLine_OnAfterValidateNo(var Rec: Record "Purchase Line"; xRec: Record "Purchase Line")
    begin
        Rec.SetItemGTIN();
    end;
}