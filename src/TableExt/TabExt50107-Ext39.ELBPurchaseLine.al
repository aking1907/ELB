tableextension 50107 "ELB Purchase Line" extends "Purchase Line" //39
{
    fields
    {
        field(50100; "ELB Item GTIN"; Code[14])
        {
            Caption = 'Item GTIN';
            DataClassification = ToBeClassified;
        }
    }

    procedure SetItemGTIN()
    var
        Item: Record Item;
    begin
        Rec."ELB Item GTIN" := '';
        if Rec.Type = Rec.Type::Item then
            if Item.Get(Rec."No.") then
                Rec."ELB Item GTIN" := Item.GTIN;
    end;
}
