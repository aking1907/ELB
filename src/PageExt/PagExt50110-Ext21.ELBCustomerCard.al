pageextension 50110 "ELB Customer Card" extends "Customer Card" //21
{
    layout
    {
        addafter(Priority)
        {
            field("ELB Convert Item UoM"; Rec."ELB Convert Item UoM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies ELB Convert Item UoM of the product.';
            }
        }
    }
}
