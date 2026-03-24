reportextension 50105 "ELB Inventory Valuation" extends "Inventory Valuation" //10139
{
    RDLCLayout = './src/ReportExt/RDLC/Rep10139-Ext50105.ELBInventoryValuation.rdlc';


    dataset
    {
        add(Item)
        {
            column(ELBItemGTIN; Item.GTIN) { }
            column(ELBGenProPostingGroup; Item."Gen. Prod. Posting Group") { }
        }
    }
}

