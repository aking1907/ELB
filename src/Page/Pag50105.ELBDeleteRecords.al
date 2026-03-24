page 50105 "ELB Delete Records"
{
    ApplicationArea = All;
    Caption = 'Delete Records';
    PageType = ConfirmationDialog;

    layout
    {
        area(content)
        {
            field(FromEntryNo; FromEntryNo) { Caption = 'From Entry No.'; }
            field(ToEntryNo; ToEntryNo) { Caption = 'To Entry No.'; }
        }
    }

    procedure GetFromEntryNo(): Integer
    begin
        exit(FromEntryNo);
    end;

    procedure SetFromEntryNo(EntryNo: Integer)
    begin
        FromEntryNo := EntryNo;
    end;

    procedure GetToEntryNo(): Integer
    begin
        exit(ToEntryNo);
    end;

    procedure SetToEntryNo(EntryNo: Integer)
    begin
        ToEntryNo := EntryNo;
    end;

    var
        FromEntryNo: Integer;
        ToEntryNo: Integer;
}
