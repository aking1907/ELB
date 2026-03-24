pageextension 50101 "ELB Item Card" extends "Item Card" //30
{
    layout
    {
        addafter("Costing Method")
        {
            field("ELB List Price"; Rec."ELB List Price")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB List Price of the Item.';
            }
        }
    }

    actions
    {
        addafter("Item Re&ferences")
        {
            action(ELBItemBarcode)
            {
                Image = BarCode;
                ApplicationArea = All;
                Caption = 'ELB Barcode References';
                ToolTip = 'Show all related Item Barcodes.';

                trigger OnAction()
                var
                    ELBBarcodeItemReference: Record "ELB Barcode Item Reference";
                    ELBBarcodeItemReferencesPage: Page "ELB Barcode Item References";
                begin
                    ELBBarcodeItemReference.FilterGroup(2);
                    ELBBarcodeItemReference.SetRange("Item No.", Rec."No.");
                    ELBBarcodeItemReference.FilterGroup(0);

                    ELBBarcodeItemReferencesPage.SetTableView(ELBBarcodeItemReference);
                    ELBBarcodeItemReferencesPage.RunModal();
                end;
            }
        }
    }
}
