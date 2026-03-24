reportextension 50100 "ELB Std. Sales - Order Conf." extends "Standard Sales - Order Conf." //1305
{
    WordLayout = './src/ReportExt/Word/Rep1305-Ext50100.ELBStdSalesOrderConf.docx';

    dataset
    {
        add(Header)
        {
            column(VOCCustomerText; VOCText()) { }
            column(RequestedDeliveryDate; Format("Requested Delivery Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
        }
    }

    local procedure VOCText(): Text
    var
        ELBGeneralSetup: Record "ELB General Setup";
        CustomerMgt: Codeunit "Customer Mgt.";
        ShipToOptions: Enum "Sales Ship-to Options";
        BillToOptions: Enum "Sales Bill-to Options";
        State: Code[20];
    begin
        State := Header."Ship-to County";
        CustomerMgt.CalculateShipBillToOptions(ShipToOptions, BillToOptions, Header);
        if ShipToOptions = ShipToOptions::"Default (Sell-to Address)" then
            State := Header."Sell-to County";

        ELBGeneralSetup.Get();
        if StrPos(ELBGeneralSetup."VOC State Filter", State) = 0 then
            exit('');

        exit('THIS IS A VOC CUSTOMER');
    end;
}
