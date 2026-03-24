pageextension 50103 "ELB Sales Order Subform" extends "Sales Order Subform" //46
{
    layout
    {
        addafter("Unit Price")
        {
            field("ELB Retail Price"; Rec."ELB Retail Price")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the retail price of the product.';
            }
            field("ELB Print Label"; Rec."ELB Print Label")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Print Label of the product.';
            }
            field("ELB Warehouse Class Code"; Rec."ELB Warehouse Class Code")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Warehouse Class Code of the product.';
            }
            field("ELBCHSQty. per Unit of Measure"; Rec."Qty. per Unit of Measure")
            {
                ApplicationArea = All;
            }
        }
        addafter("Item Reference No.")
        {
            field("ELB Part No."; Rec."ELB Part No.")
            {
                ApplicationArea = All;
                Visible = true;
            }
        }

        modify("Item Reference No.")
        {
            ApplicationArea = All;
            Visible = true;
        }
    }
}
