tableextension 50101 "ELB Sales Invoice Line" extends "Sales Invoice Line" //113
{
    fields
    {
        field(50100; "ELB Retail Price"; Decimal)
        {
            Caption = 'Retail Price';
            DataClassification = CustomerContent;
            AutoFormatExpression = GetCurrencyCode();
            AutoFormatType = 2;
            MinValue = 0;
        }
        field(50102; "ELB Warehouse Class Code"; Code[20])
        {
            Caption = 'Warehouse Class Code';
            DataClassification = CustomerContent;
            TableRelation = if (Type = const("Item")) "Warehouse Class";
        }
        field(50103; "ELB Original Quantity"; Decimal)
        {
            Caption = 'ELB Original Quantity';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 5;
        }
        field(50104; "ELB Shortcut Dimension 3 Code"; Code[20])
        {
            CaptionClass = '1,2,2';
            Caption = 'ELB Shortcut Dimension 3 Code';
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Set Entry"."Dimension Value Code" where("Dimension Set ID" = field("Dimension Set ID"),
                                                                            "Global Dimension No." = const(3)));
        }
    }
}
