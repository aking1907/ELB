reportextension 50102 "ELB Aged Accounts Receivable" extends "Aged Accounts Receivable NA" //10040
{
    RDLCLayout = './src/ReportExt/RDLC/Rep10040-Ext50102.ELBAgedAccountsReceivableNA.rdlc';

    dataset
    {
        add(Customer)
        {
            column(ELBCustomerPostingGroup; "Customer Posting Group") { }
            column(ELBCustGroupName; GetDimensionValueName(1, GetDimensionValue(1))) { }
            column(ELBProdClassName; GetDimensionValueName(2, GetDimensionValue(2))) { }
            column(ELBProdLineCode; GetDimensionValue(3)) { }
            column(ELBProdLineName; GetDimensionValueName(3, GetDimensionValue(3))) { }
            column(ELBTerritoryCode; GetDimensionValue(4)) { }
            column(ELBTerritoryName; GetDimensionValueName(4, GetDimensionValue(4))) { }
            column(ELBCompanyCode; GetDimensionValue(5)) { }
            column(ELBCompanyName; GetDimensionValueName(5, GetDimensionValue(5))) { }
            column(ELBCustClassCode; GetDimensionValue(6)) { }
            column(ELBCustClassName; GetDimensionValueName(6, GetDimensionValue(6))) { }
            column(ELBProdTypeCode; GetDimensionValue(7)) { }
            column(ELBProdTypeName; GetDimensionValueName(7, GetDimensionValue(7))) { }
        }
    }

    local procedure GetDimensionValue(GlobalDimId: Integer): Text[100]
    var
        DefaultDimension: Record "Default Dimension";
        Dimension: Record Dimension;
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        if not GeneralLedgerSetup.Get() then
            exit('');

        case GlobalDimId of
            1:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 1 Code") then
                    exit('');
            2:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 2 Code") then
                    exit('');
            3:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 3 Code") then
                    exit('');
            4:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 4 Code") then
                    exit('');
            5:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 5 Code") then
                    exit('');
            6:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 6 Code") then
                    exit('');
            7:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 7 Code") then
                    exit('');
            8:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 8 Code") then
                    exit('');
            else
                exit('');
        end;

        DefaultDimension.SetRange("Table ID", Database::Customer);
        DefaultDimension.SetRange("No.", Customer."No.");
        DefaultDimension.SetRange("Dimension Code", Dimension.Code);
        if not DefaultDimension.FindFirst() then
            exit('');

        exit(DefaultDimension."Dimension Value Code");
    end;

    local procedure GetDimensionValueName(GlobalDimId: Integer; DimensionValueCode: Code[20]): Text[100]
    var
        DimensionValue: Record "Dimension Value";
        Dimension: Record Dimension;
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        if not GeneralLedgerSetup.Get() then
            exit('');

        case GlobalDimId of
            1:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 1 Code") then
                    exit('');
            2:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 2 Code") then
                    exit('');
            3:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 3 Code") then
                    exit('');
            4:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 4 Code") then
                    exit('');
            5:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 5 Code") then
                    exit('');
            6:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 6 Code") then
                    exit('');
            7:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 7 Code") then
                    exit('');
            8:
                if not Dimension.Get(GeneralLedgerSetup."Shortcut Dimension 8 Code") then
                    exit('');
            else
                exit('');
        end;

        if not DimensionValue.Get(Dimension.Code, DimensionValueCode) then
            exit('');

        exit(DimensionValue.Name);
    end;
}
