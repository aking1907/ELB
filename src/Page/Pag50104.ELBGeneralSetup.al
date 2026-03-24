page 50104 "ELB General Setup"
{
    ApplicationArea = All;
    Caption = 'ELB General Setup';
    PageType = Card;
    SourceTable = "ELB General Setup";
    UsageCategory = Documents;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                field("Primary Key"; Rec."Primary Key") { Visible = false; Editable = false; }
                field("VOC State Filter"; Rec."VOC State Filter")
                {
                    ToolTip = 'Specifies the value of the VOC State Filter field.';
                }
                field("Shopify Customer No."; Rec."Shopify Customer No.")
                {
                    ToolTip = 'Specifies the value of the Shopify Customer No. field.';
                }
            }
            group(Posting)
            {
                Caption = 'Posting';
                field("Overwrite SO Posting Date"; Rec."Overwrite Sales Posting Date")
                {
                    ToolTip = 'Specifies the value of the Overwrite Sales Posting Date field.';
                }
                field("Overwrite PO Posting Date"; Rec."Overwrite Purch. Posting Date")
                {
                    ToolTip = 'Specifies the value of the Overwrite Purch. Posting Date field.';
                }
            }
        }
    }


    trigger OnOpenPage()
    begin
        if not Rec.IsEmpty then exit;

        Rec."VOC State Filter" := 'NY|NJ|PA|CA|NH|MA|CT|VT|ME|DC|MD|DE|RI|VA|OH|IL|OR';
        Rec.Insert();
    end;
}
