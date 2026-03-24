page 50102 "ELB Barcode Item Printing Line"
{
    ApplicationArea = All;
    Caption = 'Barcode Item Printing Line';
    PageType = ListPart;
    SourceTable = "ELB Item Label Buffer";
    SourceTableView = order(descending);

    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the value of the Id field.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the value of the Item No. field.';
                }
                field(Description; Rec."Description 1")
                {
                    ToolTip = 'Specifies the value of the Description field.';
                }
                field("Label 1"; Rec."Label 1")
                {
                    Caption = 'Barcode';
                    ToolTip = 'Specifies the value of the Label 1 field.';
                }
                field("No. Of Copies"; Rec."No. Of Copies")
                {
                    ToolTip = 'Specifies the value of the No. Of Copies field.';
                }
                field("Unit of Measure"; Rec."Unit of Measure")
                {
                    ToolTip = 'Specifies the value of the Unit of Measure field.';
                }
                field("Reference Type"; Rec."Reference Type")
                {
                    ToolTip = 'Specifies the value of the Reference Type field.';
                }
                field("Reference No."; Rec."Reference No.")
                {
                    ToolTip = 'Specifies the value of the Reference No. field.';
                }

            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectLine)
            {
                Caption = 'Select';
                Image = SelectEntries;

                trigger OnAction()
                begin
                    SetSelectedRecord();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure AddNewRecord(var ELBItemLabelBuffer: Record "ELB Item Label Buffer")
    begin
        Rec.InsertRecord(ELBItemLabelBuffer);
    end;

    procedure GetSelectedRecord(var ELBItemLabelBuffer: Record "ELB Item Label Buffer")
    begin
        ELBItemLabelBuffer.Reset();
        if not ELBItemLabelBuffer.IsEmpty then
            ELBItemLabelBuffer.DeleteAll();

        if not SelectedELBItemLabelBuffer.FindFirst() then
            exit;

        ELBItemLabelBuffer := SelectedELBItemLabelBuffer;
        ELBItemLabelBuffer.Insert();

        if not SelectedELBItemLabelBuffer.IsEmpty then
            SelectedELBItemLabelBuffer.DeleteAll();
    end;

    procedure SetSelectedRecord()
    begin
        SelectedELBItemLabelBuffer.Reset();
        if not SelectedELBItemLabelBuffer.IsEmpty then
            SelectedELBItemLabelBuffer.DeleteAll();

        SelectedELBItemLabelBuffer := Rec;
        SelectedELBItemLabelBuffer.Insert();
    end;

    procedure GetAllRecords(var ELBItemLabelBuffer: Record "ELB Item Label Buffer")
    begin
        ELBItemLabelBuffer.Reset();
        if not ELBItemLabelBuffer.IsEmpty then
            ELBItemLabelBuffer.DeleteAll();

        if Rec.FindSet() then
            repeat

                ELBItemLabelBuffer := Rec;
                ELBItemLabelBuffer.Insert();
            until Rec.Next() = 0;

        if Rec.FindFirst() then;
    end;

    var
        SelectedELBItemLabelBuffer: Record "ELB Item Label Buffer";

}
