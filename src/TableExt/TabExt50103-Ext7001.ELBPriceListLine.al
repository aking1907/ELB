tableextension 50103 "ELB Price List Line" extends "Price List Line" //7001
{
    fields
    {
        field(50100; "ELB Retail Price"; Decimal)
        {
            Caption = 'Retail Price';
            DataClassification = CustomerContent;
            AccessByPermission = tabledata "Sales Price Access" = R;
            AutoFormatExpression = Rec."Currency Code";
            AutoFormatType = 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                Rec.TestStatusDraft();
            end;
        }
        field(50102; "ELB POG"; Boolean)
        {
            Caption = 'ELB POG';
            DataClassification = CustomerContent;
        }
    }

    procedure ELBGetItemReferenceNo() ReferenceNo: Code[50]
    var
        Item: Record Item;
        SalesLine: Record "Sales Line";
        BarcodeItemReference: Record "ELB Barcode Item Reference";
        PriceListHeader: Record "Price List Header";
    begin
        if not Item.Get(Rec."Product No.") then exit;
        if not PriceListHeader.Get(Rec."Price List Code") then exit;
        if PriceListHeader."Source Type" <> PriceListHeader."Source Type"::"Customer Price Group" then exit;

        SalesLine.Type := SalesLine.Type::Item;
        SalesLine."No." := Item."No.";
        SalesLine."Unit of Measure Code" := Rec."Unit of Measure Code";
        SalesLine."Customer Price Group" := PriceListHeader."Source No.";
        if SalesLine.ELBFindReferenceNoByReferenceType(SalesLine, Enum::"ELB Barcode Reference Type"::CustomerPriceGroup, Rec."Starting Date") then
            ReferenceNo := SalesLine."Item Reference No.";
    end;
}
