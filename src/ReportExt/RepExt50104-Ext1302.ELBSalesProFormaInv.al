reportextension 50104 "ELB Sales - Pro Forma Inv" extends "Standard Sales - Pro Forma Inv" //1302
{
    RDLCLayout = './src/ReportExt/RDLC/Rep1302-Ext50104.ELBSalesProFormaInv.rdlc';

    dataset
    {
        modify(Line)
        {
            trigger OnBeforePreDataItem()
            begin
                Line.SetCurrentKey(Description);
                Line.Ascending(true);
            end;
        }

        add(Line)
        {
            column(ELBLineItemNo; "No.") { }
            column(ELBPartNo; "ELB Part No.") { }
            column(ELBItemReferenceNo; "Item Reference No.") { }
        }
    }
}
