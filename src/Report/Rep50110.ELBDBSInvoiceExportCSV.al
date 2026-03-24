report 50110 "ELB DB S.Invoice Export CSV"
{
    ApplicationArea = All;
    Caption = 'ELB DB Sales Invoice Export CSV';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;

    dataset
    {
        dataitem(SalesInvHeader; "Sales Invoice Header")
        {
            RequestFilterFields = "No.";
            trigger OnAfterGetRecord()
            begin
                ExportDataToCSV();
                CurrReport.Break();
            end;
        }
    }

    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        PaymentMethod: Record "Payment Method";

    trigger OnPreReport()
    begin
        GeneralLedgerSetup.Get();
    end;

    local procedure ExportDataToCSV()
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        FileName: Text;
        TxtBuilder: TextBuilder;
        i: Integer;
        LineNoStr: Text[10];

    begin
        CalcLineValues();
        FileName := '626_' + SalesInvHeader."No." + '.csv';

        TxtBuilder.AppendLine('CustomerID'
                      + ',' + 'BusinessUnit'
                      + ',' + 'InvoiceNbr'
                      + ',' + 'InvoiceDate'
                      + ',' + 'PONbr'
                      + ',' + 'TermsCode'
                      + ',' + 'CurrencyCode'
                      + ',' + 'InvoiceTax'
                      + ',' + 'InvoiceFreight'
                      + ',' + 'InvoiceTotal'
                      + ',' + 'Notes'
                      + ',' + 'Loc1Name1'
                      + ',' + 'Loc1Name2'
                      + ',' + 'Loc1Street1'
                      + ',' + 'Loc1Street2'
                      + ',' + 'Loc1City'
                      + ',' + 'Loc1State'
                      + ',' + 'Loc1Zip'
                      + ',' + 'Loc1Country'
                      + ',' + 'PaymentMethod'
                      + ',' + 'HeaderCustomField1'
                      + ',' + 'HeaderCustomField2'
                      + ',' + 'HeaderCustomField3'
                      + ',' + 'HeaderCustomField4'
                      + ',' + 'Attachment1'
                      + ',' + 'Attachment2'
                      + ',' + 'LineNbr'
                      + ',' + 'POLineNbr'
                      + ',' + 'Quantity'
                      + ',' + 'UofMCode'
                      + ',' + 'PartNbr'
                      + ',' + 'ItemDescription'
                      + ',' + 'UnitPrice'
                      + ',' + 'LineTax'
                      + ',' + 'LineFreight'
                      + ',' + 'LineCustomField1'
                      + ',' + 'LineCustomField2'
                      + ',' + 'LineCustomField3'
                      + ',' + 'LineCustomField4'
                      + ',' + 'EndOfLine');

        SalesInvoiceLine.Reset();
        SalesInvoiceLine.SetRange("Document No.", SalesInvHeader."No.");
        SalesInvoiceLine.SetFilter(Quantity, '<>0');

        if SalesInvoiceLine.FindSet() then
            repeat
                i += 1;
                LineNoStr := '0000' + format(i);
                LineNoStr := CopyStr(LineNoStr, StrLen(LineNoStr) - 4);

                TxtBuilder.AppendLine('IP000544'
                              + ',' + '18000'
                              + ',' + SalesInvoiceLine."Document No."
                              + ',' + format(SalesInvoiceLine."Posting Date")
                              + ',' + SalesInvHeader."External Document No."
                              + ',' + '2%10N'
                              + ',' + SalesInvHeader."Currency Code"
                              + ',' + format(SalesInvHeader."Amount Including VAT" - SalesInvHeader.Amount, 0, '<Sign><Integer><Decimals>')
                              + ',' + '0'
                              + ',' + Format(SalesInvHeader."Amount Including VAT", 0, '<Sign><Integer><Decimals>')
                              + ',' + ''
                              + ',' + SalesInvHeader."Sell-to Customer Name"
                              + ',' + SalesInvHeader."Sell-to Customer Name 2"
                              + ',' + SalesInvHeader."Sell-to Address"
                              + ',' + SalesInvHeader."Sell-to Address 2"
                              + ',' + SalesInvHeader."Sell-to City"
                              + ',' + SalesInvHeader."Sell-to County"
                              + ',' + SalesInvHeader."Sell-to Post Code"
                              + ',' + 'US'
                              + ',' + PaymentMethod.Description
                              + ',' + ''
                              + ',' + 'Direct Beauty'
                              + ',' + '0' + CopyStr(SalesInvHeader."Sell-to Customer No.", StrLen(SalesInvHeader."Sell-to Customer No.") - 1)
                              + ',' + '420'
                              + ',' + ''
                              + ',' + ''
                              + ',' + LineNoStr
                              + ',' + ''
                              + ',' + format(SalesInvoiceLine.Quantity, 0, '<Sign><Integer><Decimals>')
                              + ',' + SalesInvoiceLine."Unit of Measure Code"
                              + ',' + SalesInvoiceLine."No."
                              + ',' + SalesInvoiceLine.Description
                              + ',' + format(SalesInvoiceLine."Unit Price", 0, '<Sign><Integer><Decimals>')
                              + ',' + format(SalesInvoiceLine."Amount Including VAT" - SalesInvoiceLine.Amount, 0, '<Sign><Integer><Decimals>')
                              + ',' + ''
                              + ',' + ''
                              + ',' + ''
                              + ',' + ''
                              + ',' + ''
                              + ',' + '!');
            until SalesInvoiceLine.Next() = 0;

        TempBlob.CreateOutStream(OutS);
        OutS.WriteText(TxtBuilder.ToText());
        TempBlob.CreateInStream(InS);
        DownloadFromStream(InS, '', '', '', FileName);
    end;

    local procedure AddDoubleQuotes(FieldValue: Text): Text
    begin
        exit('"' + FieldValue + '"');
    end;

    local procedure CalcLineValues()
    begin
        SalesInvHeader.CalcFields("Amount Including VAT", Amount);

        if SalesInvHeader."Currency Code" = '' then
            SalesInvHeader."Currency Code" := GeneralLedgerSetup."LCY Code";

        Clear(PaymentMethod);
        if PaymentMethod.Get(SalesInvHeader."Payment Method Code") then;

    end;
}
