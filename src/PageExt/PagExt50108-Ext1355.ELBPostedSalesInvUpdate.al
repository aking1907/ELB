pageextension 50108 "ELB Posted Sales Inv. - Update" extends "Posted Sales Inv. - Update" //1355
{
    layout
    {
        addafter("Electronic Document")
        {
            group(ELBShippingBilling)
            {
                Caption = 'Shipping and Billing';
                field(ELBShippingAgent; Rec."Shipping Agent Code")
                {
                    ApplicationArea = All;
                    Caption = 'Agent';
                    ToolTip = 'Specifies the the Shipping Agent Code field value.';
                }
                field(ELBPackageTrackingNo; Rec."Package Tracking No.")
                {
                    ApplicationArea = All;
                    Caption = 'Package Tracking No.';
                    ToolTip = 'Specifies the the Package Tracking No. field value.';
                }
            }
        }
    }
}
