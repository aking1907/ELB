reportextension 50111 "ELB Daily Invoicing Report" extends "Daily Invoicing Report" //10050
{
    dataset
    {
        add("Sales Invoice Header")
        {
            column(Sales_Invoice_Header_Ship_to_City; "Ship-to City") { }
            column(Sales_Invoice_Header_Ship_to_CityCaption; FieldCaption("Ship-to City")) { }
            column(ELB_SIH_ShippingAgentCode; "Shipping Agent Code") { }
            column(ELB_SIH_PackageTrackingNo; "Package Tracking No.") { }
        }
        add("Sales Cr.Memo Header")
        {
            column(Sales_Cr_Memo_Header_Ship_to_City; "Ship-to City") { }
            column(Sales_Cr_Memo_Header_Ship_to_CityCaption; FieldCaption("Ship-to City")) { }
            column(ELB_CrMemo_ShippingAgentCode; "Shipping Agent Code") { }
            column(ELB_CrMemo_PackageTrackingNo; "Package Tracking No.") { }
        }
    }
    rendering
    {
        layout(ELBDailyInvoicingReport)
        {
            Type = RDLC;
            Caption = 'ELB Daily Invoicing Report';
            Summary = 'ELB Daily Invoicing Report';
            LayoutFile = './src/ReportExt/RDLC/Rep10050-Ext50111.ELBDailyInvoicingReport.rdlc';
        }
    }
}
