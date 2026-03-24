tableextension 50106 "ELB Item" extends Item //27
{
    fields
    {
        field(50100; "ELB List Price"; Decimal)
        {
            Caption = 'ELB List Price';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 5;
        }
    }
}
