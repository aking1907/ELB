pageextension 50100 "ELB Item List" extends "Item List" //31
{
    layout
    {
        addafter(Blocked)
        {
            field("ELB Purchasing Blocked"; Rec."Purchasing Blocked")
            {
                ApplicationArea = all;
                ToolTip = 'Specifies the value of the Purchasing Blocked field.';
            }
            field("ELB Sales Blocked"; Rec."Sales Blocked")
            {
                ApplicationArea = all;
                ToolTip = 'Specifies the value of the Sales Blocked field.';
            }
            field("ELB List Price"; Rec."ELB List Price")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB List Price of the Item.';
            }
            field("ELB Created At"; DT2Date(Rec.SystemCreatedAt))
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB Created At of the Item.';
                Editable = false;
            }
            field("ELB Created At DtTm"; Rec.SystemCreatedAt)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ELB Created At of the Item.';
                Visible = false;
            }
        }
        modify(Blocked)
        {
            Visible = true;
        }
        addafter(InventoryField)
        {
            field("ELB Qty. on Purch. Order"; Rec."Qty. on Purch. Order")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the quantity on purchase order.';
            }
            field("ELB Qty. on Sales Order"; Rec."Qty. on Sales Order")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the quantity on sales order.';
            }
        }
    }
    actions
    {
        addafter("Item Refe&rences")
        {
            action(ELBItemBarcode)
            {
                Image = BarCode;
                ApplicationArea = All;
                Caption = 'Barcode References';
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
