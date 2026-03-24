pageextension 50106 "ELB Posted Sales Invoices" extends "Posted Sales Invoices" //143
{
    layout
    {
        addafter("Location Code")
        {
            field("ELB Package Tracking No."; Rec."Package Tracking No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Package Tracking No.';
            }
        }
    }

    actions
    {
        addafter("&Invoice")
        {
            action(ELBCSVExportDB)
            {
                Image = ExportFile;
                ApplicationArea = All;
                Caption = 'ELB CSV Export DB';
                ToolTip = 'Export all related lines';

                trigger OnAction()
                var
                    SalesInvHeader: Record "Sales Invoice Header";
                    ReportELBDBSInvoiceExportCSV: Report "ELB DB S.Invoice Export CSV";
                begin
                    SalesInvHeader.SetRange("No.", Rec."No.");
                    ReportELBDBSInvoiceExportCSV.SetTableView(SalesInvHeader);
                    ReportELBDBSInvoiceExportCSV.Run();
                end;
            }

            action(ELBCSVExportHT)
            {
                Image = ExportFile;
                ApplicationArea = All;
                Caption = 'ELB CSV Export HT';
                ToolTip = 'Export all related lines';

                trigger OnAction()
                var
                    SalesInvHeader: Record "Sales Invoice Header";
                    ReportELBHTSInvoiceExportCSV: Report "ELB HT S.Invoice Export CSV";
                begin
                    SalesInvHeader.SetRange("No.", Rec."No.");
                    ReportELBHTSInvoiceExportCSV.SetTableView(SalesInvHeader);
                    ReportELBHTSInvoiceExportCSV.Run();
                end;
            }
        }
    }
}
