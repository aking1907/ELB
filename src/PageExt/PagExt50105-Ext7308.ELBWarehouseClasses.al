pageextension 50105 "ELB Warehouse Classes" extends "Warehouse Classes" //7308
{
    layout
    {
        addafter(Code)
        {
            field("ELB Sorting Type"; Rec."ELB Sorting Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Sorting Type of the product.';
            }
        }
    }
}
