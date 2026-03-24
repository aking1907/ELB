codeunit 50102 "ELB Delete Processed Order"
{
    trigger OnRun()
    var
        DeleteOrderCU: Codeunit "ELB Delete Processed Order";
    begin
        DeleteOrderCU.SetOrderNo(GlobalSalesHeaderNo, GlobalPurchaseHeaderNo);
        DeleteOrderCU.DeleteContextRecord();
    end;

    procedure DeleteContextRecord()
    var
        SalesHeader: Record "Sales Header";
        PurchaseHeader: Record "Purchase Header";
    begin
        if GlobalSalesHeaderNo <> '' then begin
            SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
            SalesHeader.SetRange("No.", GlobalSalesHeaderNo);
            if SalesHeader.FindFirst() then
                SalesHeader.Delete(true);

            GlobalSalesHeaderNo := '';
        end;

        // if GlobalPurchaseHeaderNo <> '' then begin
        //     PurchaseHeader.SetRange("Document Type", PurchaseHeader."Document Type"::Order);
        //     PurchaseHeader.SetRange("No.", GlobalPurchaseHeaderNo);
        //     if PurchaseHeader.FindFirst() then
        //         PurchaseHeader.Delete(true);

        //     GlobalPurchaseHeaderNo := '';
        // end;
    end;

    procedure SetRecord(var SalesHeader: Record "Sales Header")
    begin
        GlobalSalesHeaderNo := SalesHeader."No.";
    end;

    // procedure SetRecord(var PurchaseHeader: Record "Purchase Header")
    // begin
    //     GlobalPurchaseHeaderNo := PurchaseHeader."No.";
    // end;

    procedure SetOrderNo(SalesHederNo: Code[20]; PurchHeader: Code[20])
    begin
        GlobalSalesHeaderNo := SalesHederNo;
        // GlobalPurchaseHeaderNo := PurchHeader;
    end;

    var
        GlobalSalesHeaderNo: Code[20];
        GlobalPurchaseHeaderNo: Code[20];
}
