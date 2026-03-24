page 50108 "ELB Item Substitution"
{
    ApplicationArea = All;
    Caption = 'ELB Item Substitutions';
    PageType = List;
    SourceTable = "Item Substitution";
    // SourceTableTemporary = true;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Item No."; Rec."No.")
                {
                    Caption = 'Item No.';
                    ApplicationArea = All;
                }
                field("Variant Code"; Rec."Variant Code")
                {
                    Caption = 'Variant Code';
                    ApplicationArea = All;
                    Visible = false;
                }
                field(Description; GlobalItem.Description)
                {
                    Caption = 'Description';
                    ApplicationArea = All;
                }
                field("Substitute Item No."; Rec."Substitute No.")
                {
                    Caption = 'Substitute Item No.';
                    ApplicationArea = All;
                }
                field("Substitute Variant Code"; Rec."Substitute Variant Code")
                {
                    Caption = 'Substitute Variant Code';
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Substitute Description"; Rec.Description)
                {
                    Caption = 'Substitute Description';
                    ApplicationArea = All;
                }
                field(VOCCondition; GlobalVOCCondition)
                {
                    Caption = 'VOC Condition';
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        OnValidateVOCCondition();
                    end;
                }

            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetGlobalVOCCondition();

        if not GlobalItem.Get(Rec."No.") then
            GlobalItem.Description := '';
    end;

    local procedure SetGlobalVOCCondition()
    var
        SubstitutionCondition: Record "Substitution Condition";
    begin
        GlobalVOCCondition := GlobalVOCCondition::All;

        SubstitutionCondition.SetRange("No.", Rec."No.");
        SubstitutionCondition.SetRange("Variant Code", Rec."Variant Code");
        SubstitutionCondition.SetRange("Substitute No.", Rec."Substitute No.");
        SubstitutionCondition.SetRange("Substitute Variant Code", Rec."Substitute Variant Code");
        SubstitutionCondition.SetRange(Condition, VOCLbl);
        if SubstitutionCondition.FindFirst() then
            GlobalVOCCondition := GlobalVOCCondition::VOC
        else begin
            SubstitutionCondition.SetRange(Condition, NotVOCLbl);
            if SubstitutionCondition.FindFirst() then
                GlobalVOCCondition := GlobalVOCCondition::NotVOC;
        end;
    end;

    local procedure OnValidateVOCCondition()
    var
        SubstitutionCondition: Record "Substitution Condition";
    begin
        SubstitutionCondition.SetRange("No.", Rec."No.");
        SubstitutionCondition.SetRange("Variant Code", Rec."Variant Code");
        SubstitutionCondition.SetRange("Substitute No.", Rec."Substitute No.");
        SubstitutionCondition.SetRange("Substitute Variant Code", Rec."Substitute Variant Code");
        SubstitutionCondition.SetRange(Condition, VOCLbl);
        if not SubstitutionCondition.IsEmpty then
            SubstitutionCondition.DeleteAll();

        SubstitutionCondition.SetRange(Condition, NotVOCLbl);
        if not SubstitutionCondition.IsEmpty then
            SubstitutionCondition.DeleteAll();

        SubstitutionCondition.SetRange(Condition);
        if SubstitutionCondition.FindLast() then
            SubstitutionCondition."Line No." := SubstitutionCondition."Line No." + 10000;

        SubstitutionCondition."No." := Rec."No.";
        SubstitutionCondition."Variant Code" := Rec."Variant Code";
        SubstitutionCondition."Substitute No." := Rec."Substitute No.";
        SubstitutionCondition."Substitute Variant Code" := Rec."Substitute Variant Code";

        if GlobalVOCCondition = GlobalVOCCondition::VOC then begin
            SubstitutionCondition.Condition := VOCLbl;
            SubstitutionCondition.Insert(true);
        end
        else if GlobalVOCCondition = GlobalVOCCondition::NotVOC then begin
            SubstitutionCondition.Condition := NotVOCLbl;
            SubstitutionCondition.Insert(true);
        end;

        CurrPage.Update(true);
    end;


    var
        GlobalItem: Record Item;
        GlobalVOCCondition: Enum "ELB VOC Sub. Item Type";
        VOCLbl: Label 'VOC';
        NotVOCLbl: Label 'Not VOC';
}
