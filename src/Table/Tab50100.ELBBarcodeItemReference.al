table 50100 "ELB Barcode Item Reference"
{
    Caption = 'ELB Barcode Item Reference';
    DataClassification = CustomerContent;
    DrillDownPageId = "ELB Barcode Item References";

    fields
    {
        field(1; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            NotBlank = true;
            TableRelation = Item;
        }
        field(2; "Variant Code"; Code[10])
        {
            Caption = 'Variant Code';
            TableRelation = "Item Variant".Code where("Item No." = field("Item No."));
        }
        field(3; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure';
            TableRelation = "Item Unit of Measure".Code where("Item No." = field("Item No."));
        }
        field(4; "Reference Type"; Enum "ELB Barcode Reference Type")
        {
            Caption = 'Reference Type';
            trigger OnValidate()
            begin
                if ("Reference Type" <> xRec."Reference Type") and (xRec."Reference Type" <> xRec."Reference Type"::Manufacturer) then
                    "Reference Type No." := '';
            end;
        }
        field(5; "Reference Type No."; Code[20])
        {
            Caption = 'Reference Type No.';

            TableRelation = if ("Reference Type" = const(Customer)) Customer."No."
            else
            if ("Reference Type" = const(CustomerPriceGroup)) "Customer Price Group";
        }
        field(6; "Reference No."; Code[50])
        {
            Caption = 'Reference No.';
            ExtendedDatatype = Barcode;
            NotBlank = true;
        }
        field(7; "Customer Price Group Desc."; Text[100])
        {
            Caption = 'Customer Price Group';
            FieldClass = FlowField;
            CalcFormula = lookup("Customer Price Group".Description where(Code = field("Reference Type No.")));
        }
        field(9; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Customer".Name where("No." = field("Reference Type No.")));
        }
        field(10; "Starting Date"; Date)
        {
            Caption = 'Starting Date';
            trigger OnValidate()
            begin
                CheckDates();
            end;
        }
        field(11; "Ending Date"; Date)
        {
            Caption = 'Ending Date';
            trigger OnValidate()
            begin
                CheckDates();
            end;
        }
        field(12; Print; Boolean)
        {
            Caption = 'Print';
            InitValue = true;
        }
        field(13; "Part No."; Code[20])
        {
            Caption = 'Customer Part No.';
        }
        field(14; Blocked; Boolean)
        {
            Caption = 'Blocked';
            FieldClass = FlowField;
            CalcFormula = lookup(Item.Blocked where("No." = field("Item No.")));
        }
        field(15; "Purchasing Blocked"; Boolean)
        {
            Caption = 'Purchasing Blocked';
            FieldClass = FlowField;
            CalcFormula = lookup(Item."Purchasing Blocked" where("No." = field("Item No.")));
        }
        field(16; "Sales Blocked"; Boolean)
        {
            Caption = 'Sales Blocked';
            FieldClass = FlowField;
            CalcFormula = lookup(Item."Sales Blocked" where("No." = field("Item No.")));
        }
    }
    keys
    {
        key(PK; "Item No.", "Variant Code", "Reference Type", "Unit of Measure Code", "Reference Type No.", "Reference No.")
        {
            Clustered = true;
        }
    }

    local procedure CheckDates()
    var
        StartingEndingDateErr: Label '%1 %2 is before %3 %4.', Comment = '%1 and %3 = Date Captions, %2 and %4 = Date Values';
    begin
        if Rec."Ending Date" = 0D then
            exit;
        if Rec."Ending Date" < Rec."Starting Date" then
            Error(StartingEndingDateErr, Rec.FieldCaption("Ending Date"), Rec."Ending Date", Rec.FieldCaption("Starting Date"), Rec."Starting Date");
    end;
}
