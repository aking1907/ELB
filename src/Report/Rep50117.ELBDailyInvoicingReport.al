report 50117 "ELB Daily Invoicing Report"
{
    ApplicationArea = All;
    Caption = 'ELB Daily Invoicing Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = ELBExcelLayout;

    dataset
    {
        dataitem(SIH; "Sales Invoice Header")
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "Posting Date", "Bill-to Customer No.", "Salesperson Code", "Payment Terms Code";
            RequestFilterHeading = 'Sales Invoice';
            UseTemporary = true;
            column(BilltoCustomerNo; SIH."Bill-to Customer No.") { }
            column(BillToName; SIH."Bill-to Name") { }
            column(PackageTrackingNo; SIH."Package Tracking No.") { }
            column(PostingDate; SIH."Posting Date") { }
            column(PaymentTerms; SIH."Payment Terms Code") { }
            column(DocumentType; SIH."Document Exchange Identifier") { }
            column(DocumentNo; SIH."Order No.") { }
            column(Amount; SIH."Payment Discount %") { }
            column(CurrencyCode; SIH."Currency Code") { }
            column(ShipToCity; SIH."Ship-to City") { }
            column(ShippingAgent; SIH."Shipping Agent Code") { }

            trigger OnPreDataItem()
            begin
                FillDataSource();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(IncludeInvoices; IncludeInvoices)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Invoices';
                        ToolTip = 'Specifies if the report includes invoices.';
                    }
                    field(IncludeCreditMemos; IncludeCreditMemos)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Credit Memos';
                        ToolTip = 'Specifies if the report includes credit memos.';
                    }
                    field(ShowRecentDocument; ShowRecentDocument)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Recent Document';
                        ToolTip = 'Specifies if the report includes recent document.';
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnOpenPage()
        begin
            IncludeInvoices := IncludeInvoices;
            IncludeCreditMemos := IncludeCreditMemos;
        end;
    }

    rendering
    {
        layout(ELBExcelLayout)
        {
            Type = Excel;
            Caption = 'ELB Daily Invoicing Report';
            Summary = 'ELB Daily Invoicing Report';
            LayoutFile = './src/Report/Excel/Rep50117.ELBDailyInvoicingReport.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        IncludeInvoices := true;
        IncludeCreditMemos := false;
    end;

    trigger OnPreReport()
    begin
        if not (IncludeInvoices or IncludeCreditMemos) then
            Error(SelectInvoiceOrCrMememoErr);
    end;

    local procedure FillDataSource()
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        Counter: Integer;
    begin
        if not SIH.IsTemporary() then
            Error('');

        if IncludeInvoices then begin
            salesinvoiceheader.CopyFilters(SIH);
            if SalesInvoiceHeader.Findset() then
                repeat
                    SalesInvoiceHeader.CalcFields("Amount Including VAT");
                    Counter += 1;
                    SIH := SalesInvoiceHeader;
                    SIH."Order No." := SIH."No.";
                    SIH."No." := Format(Counter);
                    SIH."Document Exchange Identifier" := 'Invoice';
                    SIH."Payment Discount %" := SalesInvoiceHeader."Amount Including VAT";
                    SIH.Insert();

                    if ShowRecentDocument then
                        UseRecentDocumentOnly();
                until SalesInvoiceHeader.Next() = 0;
        end;

        if IncludeCreditMemos then begin
            SIH.CopyFilter("Posting Date", SalesCrMemoHeader."Posting Date");
            SIH.CopyFilter("Bill-to Customer No.", SalesCrMemoHeader."Bill-to Customer No.");
            SIH.CopyFilter("Salesperson Code", SalesCrMemoHeader."Salesperson Code");
            SIH.CopyFilter("Payment Terms Code", SalesCrMemoHeader."Payment Terms Code");
            SIH.CopyFilter("Shortcut Dimension 1 Code", SalesCrMemoHeader."Shortcut Dimension 1 Code");
            SIH.CopyFilter("Shortcut Dimension 2 Code", SalesCrMemoHeader."Shortcut Dimension 2 Code");
            SIH.CopyFilter("Sell-to Customer No.", SalesCrMemoHeader."Sell-to Customer No.");
            SIH.CopyFilter("Location Code", SalesCrMemoHeader."Location Code");
            SIH.CopyFilter("Tax Area Code", SalesCrMemoHeader."Tax Area Code");
            SIH.CopyFilter("Responsibility Center", SalesCrMemoHeader."Responsibility Center");

            if SalesCrMemoHeader.Findset() then
                repeat
                    SalesCrMemoHeader.CalcFields("Amount Including VAT");
                    Counter += 1;
                    SIH."Document Exchange Identifier" := 'Cr. Memo';
                    SIH."No." := Format(Counter);
                    SIH."Order No." := SalesCrMemoHeader."No.";
                    SIH."Posting Date" := SalesCrMemoHeader."Posting Date";
                    SIH."Bill-to Customer No." := SalesCrMemoHeader."Bill-to Customer No.";
                    SIH."Bill-to Name" := SalesCrMemoHeader."Bill-to Name";
                    SIH."Payment Terms Code" := SalesCrMemoHeader."Payment Terms Code";
                    SIH."Amount" := SalesCrMemoHeader."Amount";
                    SIH."Amount Including VAT" := SalesCrMemoHeader."Amount Including VAT";
                    SIH."Currency Code" := SalesCrMemoHeader."Currency Code";
                    SIH."Ship-to City" := SalesCrMemoHeader."Ship-to City";
                    SIH."Shipping Agent Code" := SalesCrMemoHeader."Shipping Agent Code";
                    SIH."Package Tracking No." := SalesCrMemoHeader."Package Tracking No.";
                    SIH."Payment Discount %" := SalesCrMemoHeader."Amount Including VAT";
                    SIH.Insert();

                    if ShowRecentDocument then
                        UseRecentDocumentOnly();
                until SalesInvoiceHeader.Next() = 0;
        end;

        SIH.SetCurrentKey("Bill-to Customer No.", "Posting Date");
    end;

    local procedure UseRecentDocumentOnly()
    begin
        SIH.SetRange("Bill-to Customer No.", SIH."Bill-to Customer No.");
        SIH.SetCurrentKey("Posting Date");
        SIH.Ascending(false);
        SIH.FindFirst();
        SIH.SetFilter("No.", '<>%1', SIH."No.");
        if SIH.Findset() then
            SIH.DeleteAll();

        SIH.Reset();
    end;

    var
        IncludeInvoices: Boolean;
        IncludeCreditMemos: Boolean;
        ShowRecentDocument: Boolean;
        SelectInvoiceOrCrMememoErr: Label 'You must Include either Invoices or Credit Memos.';
}

