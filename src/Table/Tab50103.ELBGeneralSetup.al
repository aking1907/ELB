table 50103 "ELB General Setup"
{
    Caption = 'ELB General Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[20])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(2; "VOC State Filter"; Text[100])
        {
            Caption = 'VOC State Filter';
            DataClassification = CustomerContent;
        }
        field(3; "Overwrite Sales Posting Date"; Boolean)
        {
            Caption = 'Overwrite Sales Posting Date';
            DataClassification = CustomerContent;
        }
        field(4; "Overwrite Purch. Posting Date"; Boolean)
        {
            Caption = 'Overwrite Purch. Posting Date';
            DataClassification = CustomerContent;
        }
        field(5; "Shopify Customer No."; Code[20])
        {
            Caption = 'Shopify Customer No.';
            TableRelation = "Customer";
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

}
