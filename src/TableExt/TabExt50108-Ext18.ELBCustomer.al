tableextension 50108 "ELB Customer" extends Customer //18
{
    fields
    {
        field(50100; "ELB Convert Item UoM"; Code[10])
        {
            Caption = 'ELB Convert Item UoM';
            DataClassification = CustomerContent;
            TableRelation = "Unit of Measure";
        }
        field(50101; "ELB Invoices (LCY)"; Decimal)
        {
            AutoFormatType = 1;
            CalcFormula = sum("Cust. Ledger Entry"."Sales (LCY)" where("Customer No." = field("No."),
                                                                        "Global Dimension 1 Code" = field("Global Dimension 1 Filter"),
                                                                        "Global Dimension 2 Code" = field("Global Dimension 2 Filter"),
                                                                        "Posting Date" = field("Date Filter"),
                                                                        "Sales (LCY)" = filter('>0&<1000000000'),
                                                                        "Currency Code" = field("Currency Filter")));
            Caption = 'ELB Invoices (LCY)';
            Editable = false;
            FieldClass = FlowField;
            ToolTip = 'Specifies the total net amount of invoices to the customer in LCY.';
        }
    }
}
