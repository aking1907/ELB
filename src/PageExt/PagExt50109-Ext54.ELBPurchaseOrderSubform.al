pageextension 50109 "ELB Purchase Order Subform" extends "Purchase Order Subform" //54
{
    layout
    {
        addafter("No.")
        {
            field("ELB Item GTIN"; Rec."ELB Item GTIN")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies Item GTIN of the product.';
            }
        }
    }
}
