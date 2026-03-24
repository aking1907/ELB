pageextension 50113 "ELB Customer List" extends "Customer List" //22
{
    layout
    {
        addlast(Control1)
        {
            field(ELBCity; Rec.City)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the city of the customer.';
                Visible = false;
            }
            field(ELBCounty; Rec.County)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the county of the customer.';
                Visible = false;
            }
        }
        addafter("Sales (LCY)")
        {
            field(ELBInvoicesLCY; Rec."ELB Invoices (LCY)")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the total net amount of invoices to the customer in LCY.';
                Visible = true;
            }
        }
    }
}
