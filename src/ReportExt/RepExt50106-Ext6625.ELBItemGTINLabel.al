reportextension 50106 "ELB Item GTIN Label" extends "Item GTIN Label" //6625
{
    WordLayout = './src/ReportExt/Word/Rep6625-Ext50106.ELBItemGTINLabel.docx';

    dataset
    {
        add(Items)
        {
            column(PurchUnitofMeasure; "Purch. Unit of Measure") { }
            column(QtyPerPurchUOM; QtyPerPurchUOM) { }
            column(PurchUoMWithQty; PurchUoMWithQty) { }
            column(ItemLabelText; ItemLabelText) { }
        }
        modify(Items)
        {
            trigger OnAfterAfterGetRecord()
            var
                ItemUnitofMeasure: Record "Item Unit of Measure";
            begin
                QtyPerPurchUOM := 0;
                PurchUoMWithQty := '';
                ItemLabelText := Items.Description + ', ' + Items."No.";

                if ItemUnitofMeasure.Get(Items."No.", Items."Purch. Unit of Measure") then begin
                    QtyPerPurchUOM := ItemUnitofMeasure."Qty. per Unit of Measure";
                    ItemLabelText += ', ' + Items."Purch. Unit of Measure" + ', ' + format(QtyPerPurchUOM, 0, '<Precision,0:2><Sign><Integer><Decimals>');
                end;
            end;
        }
    }

    var
        QtyPerPurchUOM: Decimal;
        PurchUoMWithQty: Text[50];
        ItemLabelText: Text[250];

}
