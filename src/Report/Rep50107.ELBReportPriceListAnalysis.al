report 50107 "ELB Report Price List Analysis"
{
    ApplicationArea = All;
    Caption = 'ELB Report Price List Analysis';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = Excel;
    ExcelLayout = './src/Report/EXCEL/Rep50107.ELBReportPriceListAnalysis.xlsx';

    dataset
    {
        dataitem(PriceListLine; "Price List Line")
        {
            UseTemporary = true;
            column(PriceType; "Price Type") { }
            column(ProductNo; "Product No.") { }
            column(Description; Description) { }
            column(UnitofMeasureCode; "Unit of Measure Code") { }
            column(MinimumQuantity; "Minimum Quantity") { }
            column(UnitPrice; "Unit Price") { }
            column(ELBRetailPrice; "ELB Retail Price") { }
            column(AllowInvoiceDisc; "Allow Invoice Disc.") { }
            column(AllowLineDisc; "Allow Line Disc.") { }
            column(CurrencyCode; "Currency Code") { }
            column(StartingDate; "Starting Date") { }
            column(EndingDate; "Ending Date") { }
            // column(UnitCost; ItemUnitCost) { }
            column(LineDiscount; "Line Discount %") { }
            column(PriceListCode; "Price List Code") { }
            column(CustomerGroupDesc; CustomerGroupDesc) { }
            column(LineNo; "Line No.") { }
            column(SourceType; "Source Type") { }
            column(SourceNo; "Source No.") { }
            column(ReferenceNo; PriceListLine.ELBGetItemReferenceNo()) { }
            // column(ELBListPrice; ELBListPrice) { }
            // column(ItemBlocked; ItemBlocked) { }
            // column(PurchaseBlocked; PurchaseBlocked) { }
            column(POG; "ELB POG") { }

            dataitem(Item; Item)
            {
                DataItemLinkReference = PriceListLine;

                DataItemLink = "No." = field("Product No.");
                RequestFilterFields = "Gen. Prod. Posting Group", "Inventory Posting Group";


                column(ItemUnitCost; Item."Unit Cost") { }
                column(ELBListPrice; Item."ELB List Price") { }
                column(ItemBlocked; Item.Blocked) { }
                column(PurchaseBlocked; Item."Purchasing Blocked") { }
                column(GenProdPostingGroup; Item."Gen. Prod. Posting Group") { }
                column(InventoryPostingGroup; Item."Inventory Posting Group") { }
            }



            trigger OnAfterGetRecord()
            var

                DimensionValue: Record "Dimension Value";
            begin


                // ItemUnitCost := 0;
                // ELBListPrice := 0;
                CustomerGroupDesc := '';

                // if Item.Get("Product No.") then begin
                // ItemUnitCost := Item."Unit Cost";
                // ELBListPrice := Item."ELB List Price";
                // ItemBlocked := Item.Blocked;
                // PurchaseBlocked := Item."Purchasing Blocked";
                // end;

                if DimensionValue.Get('CUST GROUP', PriceListLine."Price List Code") then
                    CustomerGroupDesc := DimensionValue.Name;


            end;

            trigger OnPreDataItem()
            var
                ItemLocal: Record Item;
                PriceListLineLocal: Record "Price List Line";

                PriceListHeader: Record "Price List Header";
            begin
                ItemLocal.CopyFilters(Item);
                PriceListLineLocal.CopyFilters(PriceListLine);
                if PriceListLineLocal.FindSet() then
                    repeat
                        ItemLocal.SetRange("No.", PriceListLineLocal."Product No.");
                        if ItemLocal.FindFirst() then begin
                            PriceListLine := PriceListLineLocal;

                            if PriceListHeader.Get(PriceListLine."Price List Code") then begin
                                PriceListLine."Source Type" := PriceListHeader."Source Type";
                                PriceListLine."Source No." := PriceListHeader."Source No.";
                            end;
                            PriceListLine.Insert();
                        end;
                    until PriceListLineLocal.Next = 0;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    var
        // ItemUnitCost: Decimal;
        // ELBListPrice: Decimal;
        // ItemBlocked: Boolean;
        // PurchaseBlocked: Boolean;
        CustomerGroupDesc: Text[100];
        BarcodeReferenceNo: Code[50];
}
