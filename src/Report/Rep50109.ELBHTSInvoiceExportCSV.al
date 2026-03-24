report 50109 "ELB HT S.Invoice Export CSV"
{
    ApplicationArea = All;
    Caption = 'ELB HT Sales Invoice Export CSV';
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


    local procedure ExportDataToCSV()
    var
        SalesInvLine: Record "Sales Invoice Line";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        FileName: Text;
        TxtBuilder: TextBuilder;
        i: Integer;
        LineNoStr: Text[10];
        ItemReference: Text[50];
    begin
        FileName := SalesInvHeader."No." + '.csv';

        SalesInvHeader.CalcFields(Amount, "Amount Including VAT");

        TxtBuilder.AppendLine('H'
                      + ',' + '810'
                      + ',' + SalesInvHeader."Sell-to Customer No."
                      + ',' + SalesInvHeader."No."
                      + ',' + format(SalesInvHeader."Posting Date")
                      + ',,' + format(SalesInvHeader."Posting Date")
                      + ',,,,SCAC,BEST'
                      + ',' + SalesInvHeader."Sell-to Customer Name"
                      + ',' + SalesInvHeader."Sell-to Address"
                      + ',' + SalesInvHeader."Sell-to Address 2"
                      + ',' + SalesInvHeader."Sell-to City"
                      + ',' + SalesInvHeader."Sell-to County"
                      + ',' + SalesInvHeader."Sell-to Post Code"
                      + ',USA'
                      + ',' + SalesInvHeader."Sell-to Customer No."
                      + ',' + SalesInvHeader."Sell-to Customer Name"
                      + ',' + SalesInvHeader."Sell-to Address"
                      + ',' + SalesInvHeader."Sell-to Address 2"
                      + ',' + SalesInvHeader."Sell-to City"
                      + ',' + SalesInvHeader."Sell-to County"
                      + ',' + SalesInvHeader."Sell-to Post Code"
                      + ',USA,'
                      + ',' + format(SalesInvHeader."Posting Date")
                      + ',01,15,0,0,,,,0'
                      + ',' + format(SalesInvHeader.Amount, 0, '<Sign><Integer><Decimals>'));

        SalesInvLine.Reset();
        SalesInvLine.SetRange("Document No.", SalesInvHeader."No.");
        SalesInvLine.SetFilter(Quantity, '<>0');

        if SalesInvLine.FindSet() then
            repeat
                i += 1;
                LineNoStr := '0000' + format(i);
                LineNoStr := CopyStr(LineNoStr, StrLen(LineNoStr) - 4);
                ItemReference := '000000000000' + SalesInvLine."Item Reference No.";
                ItemReference := CopyStr(ItemReference, StrLen(ItemReference) - 11);

                TxtBuilder.AppendLine('l'
                              + ',' + LineNoStr
                              + ',' + SalesInvLine."No."
                              + ',' + ItemReference
                              + ','
                              + ',' + SalesInvLine.Description
                              + ',' + format(SalesInvLine.Quantity, 0, '<Sign><Integer><Decimals>')
                              + ',' + SalesInvLine."Unit of Measure Code"
                              + ',' + format(SalesInvLine."Unit Price", 0, '<Sign><Integer><Decimals>')
                              + ',' + format(SalesInvLine.Quantity, 0, '<Sign><Integer><Decimals>')
                              + ',,,,');
            until SalesInvLine.Next() = 0;

        TempBlob.CreateOutStream(OutS);
        OutS.WriteText(TxtBuilder.ToText());
        TempBlob.CreateInStream(InS);
        DownloadFromStream(InS, '', '', '', FileName);
    end;

    local procedure AddDoubleQuotes(FieldValue: Text): Text
    begin
        exit('"' + FieldValue + '"');
    end;

}
