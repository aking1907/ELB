tableextension 50102 "ELB Sales Line Archive" extends "Sales Line Archive" //5108
{
    fields
    {
        field(50100; "ELB Retail Price"; Decimal)
        {
            Caption = 'ELB Retail Price';
            DataClassification = CustomerContent;
            AccessByPermission = tabledata "Sales Price Access" = R;
            AutoFormatExpression = Rec."Currency Code";
            AutoFormatType = 2;
            MinValue = 0;
        }
        field(50101; "ELB Print Label"; Boolean)
        {
            Caption = 'ELB Print Label';
            DataClassification = CustomerContent;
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
    }
}