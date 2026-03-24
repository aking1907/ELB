table 50101 "ELB Item Label Buffer"
{
    Caption = 'ELB Item Label Buffer';
    TableType = Temporary;
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { Caption = 'Id'; AutoIncrement = true; }
        field(2; "Label 1"; Text[50])
        {
            Caption = 'Label 1';
            TableRelation = if ("Reference Type" = const(Custom)) "ELB Barcode Item Reference"."Reference No." where("Item No." = field("Item No."));
            ValidateTableRelation = false;
        }
        field(3; "Label 2"; Text[50]) { Caption = 'Label 2'; }
        field(4; "Label 3"; Text[50]) { Caption = 'Label 3'; }
        field(5; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item."No.";

            trigger OnValidate()
            var
                Item: Record Item;
            begin
                Rec."Unit of Measure" := '';

                if Item.Get(Rec."Item No.") then begin
                    Rec."Unit of Measure" := Item."Base Unit of Measure";
                    Rec."Description 1" := Item."Description 2";
                end;

                SetBarcodeValue();
            end;
        }
        field(6; "Unit of Measure"; Code[10])
        {
            Caption = 'Unit of Measure';
            TableRelation = "Item Unit of Measure".Code where("Item No." = field("Item No."));

            trigger OnValidate()
            begin
                SetBarcodeValue();
            end;
        }
        field(7; "Reference Type"; Enum "ELB Print Barcode Item Type")
        {
            Caption = 'Reference Type';
            trigger OnValidate()
            begin
                Rec.Validate("Reference No.", '');
            end;
        }
        field(8; "Reference No."; Code[20])
        {
            Caption = 'Reference No.';

            TableRelation = if ("Reference Type" = const(Customer)) Customer."No."
            else
            if ("Reference Type" = const(CustomerPriceGroup)) "Customer Price Group".Code;

            trigger OnValidate()
            begin
                SetBarcodeValue();
            end;
        }
        field(9; "No. Of Copies"; Integer) { Caption = 'No. Of Copies'; MinValue = 1; }
        field(10; "Description 1"; Text[100]) { Caption = 'Description 1'; }
        field(11; "Description 2"; Text[100]) { Caption = 'Description 2'; }
        field(12; "Description 3"; Text[100]) { Caption = 'Description 3'; }
        field(13; "Label Size"; Enum "ELB Label Size") { Caption = 'Label Size'; }
        field(14; "Pack Size"; Text[50]) { Caption = 'Pack Size'; }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }

    procedure InsertRecord(var ELBItemLabelBuffer: Record "ELB Item Label Buffer")
    begin
        Rec.Reset();
        if Rec.FindLast() then;
        ELBItemLabelBuffer."Entry No." := Rec."Entry No." + 1;
        Rec := ELBItemLabelBuffer;
        Rec.Insert();
    end;

    local procedure SetBarcodeValue()
    var
        SalesLine: Record "Sales Line";
    begin
        SalesLine.Type := SalesLine.Type::Item;
        SalesLine."No." := Rec."Item No.";
        SalesLine."Unit of Measure Code" := Rec."Unit of Measure";
        SalesLine."Sell-to Customer No." := Rec."Reference No.";
        SalesLine."Customer Price Group" := Rec."Reference No.";

        Rec."Label 1" := '';
        if Rec."Reference Type" = Rec."Reference Type"::Customer then
            SalesLine.ELBFindReferenceNoByReferenceType(SalesLine, Enum::"ELB Barcode Reference Type"::Customer, Today());
        if Rec."Reference Type" = Rec."Reference Type"::CustomerPriceGroup then
            SalesLine.ELBFindReferenceNoByReferenceType(SalesLine, Enum::"ELB Barcode Reference Type"::CustomerPriceGroup, Today());
        if Rec."Reference Type" = Rec."Reference Type"::Manufacturer then
            SalesLine.ELBFindReferenceNoByReferenceType(SalesLine, Enum::"ELB Barcode Reference Type"::Manufacturer, Today());

        Rec."Label 1" := SalesLine."Item Reference No.";
    end;

}
