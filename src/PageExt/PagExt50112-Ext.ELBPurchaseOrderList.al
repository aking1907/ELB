pageextension 50112 "ELB Purchase Order List" extends "Purchase Order List" //9307
{
    layout
    {
        addlast(Control1)
        {
            field("ELB Expected Receipt Date"; Rec."Expected Receipt Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the expected receipt date of the purchase order.';
            }
        }
    }
}
