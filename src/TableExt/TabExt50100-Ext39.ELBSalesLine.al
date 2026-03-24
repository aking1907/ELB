tableextension 50100 "ELB Sales Line" extends "Sales Line" //39
{
    fields
    {
        field(50100; "ELB Retail Price"; Decimal)
        {
            Caption = 'Retail Price';
            DataClassification = CustomerContent;
            AutoFormatExpression = Rec."Currency Code";
            AutoFormatType = 2;
            MinValue = 0;
        }
        field(50101; "ELB Print Label"; Boolean)
        {
            Caption = 'Print Label';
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
        field(50104; "ELB Part No."; Code[20])
        {
            Caption = 'Customer Part No.';

            trigger OnValidate()
            var
                ELBBarcodeItemReference: Record "ELB Barcode Item Reference";
                SalesHeader: Record "Sales Header";
            begin
                if Rec."ELB Part No." = '' then exit;
                if not SalesHeader.Get(Rec."Document Type", Rec."Document No.") then exit;

                ELBBarcodeItemReference.SetRange("Reference Type", ELBBarcodeItemReference."Reference Type"::CustomerPriceGroup);
                ELBBarcodeItemReference.SetRange("Reference Type No.", SalesHeader."Customer Price Group");
                ELBBarcodeItemReference.SetRange("Part No.", Rec."ELB Part No.");
                ELBBarcodeItemReference.SetFilter("Starting Date", '%1|<=%2', 0D, WorkDate());
                ELBBarcodeItemReference.SetFilter("Ending Date", '%1|>=%2', 0D, WorkDate());

                if ELBBarcodeItemReference.IsEmpty() then exit;
                ELBBarcodeItemReference.FindFirst();

                if Rec.Type <> Rec.Type::Item then
                    Rec.Validate(Type, Rec.Type::Item);

                if Rec."No." = ELBBarcodeItemReference."Item No." then exit;

                if Rec."No." <> '' then
                    if not Confirm('Do you want overwrite No. %1 by %2?', true, Rec."No.", ELBBarcodeItemReference."Item No.") then exit;

                Rec.Validate("No.", ELBBarcodeItemReference."Item No.");

                ELBBarcodeItemReference.SetFilter("Item No.", '<>%1', ELBBarcodeItemReference."Item No.");
                if not ELBBarcodeItemReference.IsEmpty then
                    Error('Incorrect configuration identified! Multiple Item No. are related to Part No. %1.', Rec."ELB Part No.");
            end;
        }
    }

    procedure ELBSalesLineUpdateReference()
    var
        ELBBarcodeItemReference: Record "ELB Barcode Item Reference";
    begin
        if Rec.Type <> Rec.Type::Item then exit;
        if Rec."No." = '' then exit;

        Rec.CalcFields("Posting Date");

        Rec."Item Reference Type" := Rec."Item Reference Type"::" ";
        Rec."Item Reference Type No." := '';
        Rec."Item Reference No." := '';
        Rec."ELB Part No." := '';
        Rec."ELB Print Label" := false;

        ELBFindReferenceNoByReferenceType(Rec, ELBBarcodeItemReference."Reference Type"::Customer, Rec."Posting Date");
        if Rec."Item Reference No." = '' then
            ELBFindReferenceNoByReferenceType(Rec, ELBBarcodeItemReference."Reference Type"::CustomerPriceGroup, Rec."Posting Date");
        if Rec."Item Reference No." = '' then
            ELBFindReferenceNoByReferenceType(Rec, ELBBarcodeItemReference."Reference Type"::Manufacturer, Rec."Posting Date");
    end;

    procedure ELBFindReferenceNoByReferenceType(var SalesLine: Record "Sales Line"; ReferenceType: Enum "ELB Barcode Reference Type"; RequestDate: Date): Boolean
    var
        ELBBarcodeItemReference: Record "ELB Barcode Item Reference";
    begin
        ELBBarcodeItemReference.SetRange("Item No.", SalesLine."No.");
        ELBBarcodeItemReference.SetRange("Variant Code", SalesLine."Variant Code");
        ELBBarcodeItemReference.SetRange("Reference Type", ReferenceType);
        if ReferenceType = ReferenceType::Customer then
            ELBBarcodeItemReference.SetRange("Reference Type No.", SalesLine."Sell-to Customer No.");
        if ReferenceType = ReferenceType::CustomerPriceGroup then
            ELBBarcodeItemReference.SetRange("Reference Type No.", SalesLine."Customer Price Group");

        ELBBarcodeItemReference.SetFilter("Starting Date", '%1|<=%2', 0D, RequestDate);
        ELBBarcodeItemReference.SetFilter("Ending Date", '%1|>=%2', 0D, RequestDate);

        ELBBarcodeItemReference.SetRange("Unit of Measure Code", SalesLine."Unit of Measure Code");
        if ELBBarcodeItemReference.IsEmpty then
            ELBBarcodeItemReference.SetRange("Unit of Measure Code", '');

        if ELBBarcodeItemReference.FindFirst() then begin
            SalesLine."Item Reference Type" := SalesLine."Item Reference Type"::"Bar Code";
            SalesLine."Item Reference Type No." := '';
            SalesLine."Item Reference No." := ELBBarcodeItemReference."Reference No.";
            SalesLine."ELB Print Label" := ELBBarcodeItemReference.Print;
            // if SalesLine."ELB Part No." = '' then
            SalesLine."ELB Part No." := ELBBarcodeItemReference."Part No.";
            exit(true);
        end;
    end;
}
