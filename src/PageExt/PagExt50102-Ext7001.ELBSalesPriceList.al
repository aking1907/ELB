pageextension 50102 "ELB Sales Price List" extends "Price List Lines" //7001
{
    layout
    {
        addafter("Unit Price")
        {
            field("ELB Retail Price"; Rec."ELB Retail Price")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the retail price of the product.';
                Style = StrongAccent;
            }
            field("ELB Reference No."; Rec.ELBGetItemReferenceNo())
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB Reference No. of the product.';
                Editable = false;
            }
            field("ELB POG"; Rec."ELB POG")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB POG of the product.';
            }
        }
    }
}
