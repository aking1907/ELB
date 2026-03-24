pageextension 50111 "ELB Sales Order List" extends "Sales Order List"
{
    layout
    {
        addafter(Status)
        {
            field("ELB Delete After Posting"; Rec."ELB Delete After Posting")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(ELBIsVOCState; GlobalIsVOCState)
            {
                Caption = 'ELB Is VOC State';
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CalcIsVOCState();
    end;


    local procedure CalcIsVOCState()
    var
        ELBGeneralSetup: Record "ELB General Setup";
        TempSalesHeader: Record "Sales Header" temporary;
    begin
        if not TempSalesHeader.IsTemporary() then
            Error('');

        GlobalIsVOCState := false;
        if Rec."Ship-to County" = '' then exit;

        ELBGeneralSetup.Get();
        if ELBGeneralSetup."VOC State Filter" = '' then exit;

        TempSalesHeader := Rec;
        TempSalesHeader.Insert();

        TempSalesHeader.SetFilter("Ship-to County", ELBGeneralSetup."VOC State Filter");
        GlobalIsVOCState := not TempSalesHeader.IsEmpty();
    end;


    var
        GlobalIsVOCState: Boolean;
}
