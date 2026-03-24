reportextension 50103 "ELB Standard Purchase - Order" extends "Standard Purchase - Order" //1322
{
    WORDLayout = './src/ReportExt/Word/Rep1322-Ext50103.ELBStandardPurchaseOrder.docx';

    dataset
    {
        modify("Purchase Header")
        {
            trigger OnAfterAfterGetRecord()
            begin
                AddPhoneToShipToAddr();
            end;
        }
        modify("Purchase Line")
        {
            trigger OnAfterAfterGetRecord()

            begin
                Clear(Item);
                if "Purchase Line".Type <> "Purchase Line".Type::Item then exit;
                if Item.Get("Purchase Line"."No.") then;
            end;
        }
        add("Purchase Line")
        {
            column(ItemGTIN; Item.GTIN) { }
        }
    }


    local procedure AddPhoneToShipToAddr()
    var
        Location: Record Location;
        i: Integer;
        skip: Boolean;
    begin
        if not Location.Get("Purchase Header"."Location Code") then
            exit;

        for i := 1 to 8 do begin
            if not skip and (ShipToAddr[i] = '') then begin
                ShipToAddr[i] := Location."Phone No.";
                skip := true;
            end;
        end;
    end;

    var
        Item: Record Item;
}
