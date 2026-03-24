pageextension 50107 "ELB Bank Acc. Ledger Entries" extends "Bank Account Ledger Entries" //372
{
    layout
    {
        addafter(Description)
        {
            field("ELB External Document No."; Rec."External Document No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies External Document No. of the product.';
            }
        }
    }
}
