report 50116 "ELB Posted Sal. Inv. Lines"
{
    ApplicationArea = All;
    Caption = 'ELB Posted Sal. Inv. Lines';
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = ELBDefaultRDLCLayout;
    // DefaultLayout = Excel;
    // ExcelLayout = './src/Report/EXCEL/Rep50116.ELBPostedSalInvLines.xlsx';

    dataset
    {
        dataitem(Header; "Sales Invoice Header")
        {
            RequestFilterFields = "Posting Date", "Bill-to Customer No.";
            column(DocumentNo; "No.") { }
            column(CustomerNo; "Sell-to Customer No.") { }
            column(Name; "Bill-to Name") { }
            column(PostingDate; Format("Posting Date", 0, '<Month,2>/<Day,2>/<Year4>')) { }
            column(CustLedgerEntryNo; "Cust. Ledger Entry No.") { }
            column(AppliedDocNo; ListOfAppliedDocNo) { }
            column(AppliedDocType; ListOfAppliedDocType) { }
            column(AppliedPostingDate; ListOfAppliedPostingDate) { }
            column(AppliedExtDocNo; ListOfAppliedExtDocNo) { }
            column(TotalAmount; Amount) { DecimalPlaces = 2 : 2; }
            column(RemainingAmount; RemainingAmount) { DecimalPlaces = 2 : 2; }
            dataitem(Line; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Header;
                UseTemporary = true;

                column(CustClassCode; "Shortcut Dimension 1 Code") { }
                column(CalcTypeCode; CalcTypeCode) { }
                column(CalcTypeAmount; "Line Amount") { DecimalPlaces = 2 : 2; }

                trigger OnAfterGetRecord()
                begin
                    CalcTypeCode := Line."Shortcut Dimension 2 Code";
                    if CalcType = CalcType::ProdLine then begin
                        Line.CalcFields("ELB Shortcut Dimension 3 Code");
                        CalcTypeCode := Line."ELB Shortcut Dimension 3 Code";
                    end;
                end;
            }

            trigger OnPreDataItem()
            begin
                AppliedToDocNoFilter := Header.GetFilter("Applies-to Doc. No.");
                Header.SetRange("Applies-to Doc. No.");
            end;

            trigger OnAfterGetRecord()
            begin
                InitLines(Header."No.");
                GetListOfAppliedDocNo();
                ApplyExtDocNoFilters(Header."No.");
                ApplyExtDocDateFilters(Header."No.");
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
                    field(CalcType; CalcType)
                    {
                        ApplicationArea = All;
                    }
                    field(ExtDocNoFilter; AppliedExtDocNoFilter)
                    {
                        ApplicationArea = All;
                    }
                    field(ExtDocPostingDateFilter; AppliedExtDocPostingDateFilter)
                    {
                        ApplicationArea = All;
                        trigger OnValidate()
                        var
                            myInt: Integer;
                        begin
                            TempGlobalSalesHeader.SetFilter("Posting Date", AppliedExtDocPostingDateFilter);
                            AppliedExtDocPostingDateFilter := TempGlobalSalesHeader.GetFilter("Posting Date");
                        end;
                    }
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

    rendering
    {
        layout(ELBDefaultRDLCLayout)
        {
            Type = Excel;
            Caption = 'ELB Posted Sal. Inv. Lines';
            Summary = 'ELB Posted Sal. Inv. Lines';
            LayoutFile = './src/Report/EXCEL/Rep50116.ELBPostedSalInvLines.xlsx';
        }
    }
    local procedure GetListOfAppliedDocNo()
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        CustLedgerEntry2: Record "Cust. Ledger Entry";
        DetailedCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
        DetailedCustLedgEntry2: Record "Detailed Cust. Ledg. Entry";
        TempSalesInvoiceHeader: Record "Sales Invoice Header" temporary;
        TempIncomingDocument: Record "Incoming Document" temporary;
        CustLedgerEntryNo: Integer;
    begin
        ListOfAppliedDocNo := '';
        ListOfAppliedDocType := '';
        ListOfAppliedPostingDate := '';
        ListOfAppliedExtDocNo := '';
        RemainingAmount := 0;

        CustLedgerEntryNo := Header."Cust. Ledger Entry No.";
        if not CustLedgerEntry.Get(CustLedgerEntryNo) then exit;
        CustLedgerEntry.CalcFields("Remaining Amount");
        RemainingAmount := CustLedgerEntry."Remaining Amount";

        DetailedCustLedgEntry.SetRange("Cust. Ledger Entry No.", CustLedgerEntryNo);
        DetailedCustLedgEntry.SetRange("Entry Type", DetailedCustLedgEntry."Entry Type"::Application);
        DetailedCustLedgEntry.SetRange(Unapplied, false);
        if DetailedCustLedgEntry.FindSet() then
            repeat
                if (DetailedCustLedgEntry."Applied Cust. Ledger Entry No." = CustLedgerEntryNo) then begin
                    DetailedCustLedgEntry2.SetRange("Applied Cust. Ledger Entry No.", CustLedgerEntryNo);
                    DetailedCustLedgEntry2.SetFilter("Cust. Ledger Entry No.", '<>%1', CustLedgerEntryNo);
                    if DetailedCustLedgEntry2.FindSet() then
                        repeat
                            if CustLedgerEntry.Get(DetailedCustLedgEntry2."Cust. Ledger Entry No.") then begin
                                TempSalesInvoiceHeader."No." := CustLedgerEntry."Document No.";
                                TempSalesInvoiceHeader."Your Reference" := format(CustLedgerEntry."Document Type");

                                CustLedgerEntry2.Reset();
                                CustLedgerEntry2.Get(DetailedCustLedgEntry2."Applied Cust. Ledger Entry No.");
                                TempSalesInvoiceHeader."Error Description" := format(CustLedgerEntry2."Posting Date", 0, '<Month,2>/<Day,2>/<Year4>');
                                TempSalesInvoiceHeader."Certificate Serial No." := CustLedgerEntry2."External Document No.";

                                if TempSalesInvoiceHeader.Insert() then;
                            end;
                        until DetailedCustLedgEntry2.Next() = 0;
                end else begin
                    TempSalesInvoiceHeader."No." := DetailedCustLedgEntry."Document No.";
                    TempSalesInvoiceHeader."Your Reference" := format(DetailedCustLedgEntry."Document Type");

                    CustLedgerEntry2.Reset();
                    CustLedgerEntry2.Get(DetailedCustLedgEntry."Applied Cust. Ledger Entry No.");
                    TempSalesInvoiceHeader."Error Description" := format(CustLedgerEntry2."Posting Date", 0, '<Month,2>/<Day,2>/<Year4>');
                    TempSalesInvoiceHeader."Certificate Serial No." := CustLedgerEntry2."External Document No.";

                    if TempSalesInvoiceHeader.Insert() then;
                end;
            until DetailedCustLedgEntry.Next() = 0;

        CustLedgerEntry.SetCurrentKey("Closed by Entry No.");
        CustLedgerEntry.SetRange("Closed by Entry No.", CustLedgerEntryNo);
        if CustLedgerEntry.FindSet() then
            repeat
                TempSalesInvoiceHeader."No." := CustLedgerEntry."Document No.";
                TempSalesInvoiceHeader."Your Reference" := format(CustLedgerEntry."Document Type");
                TempSalesInvoiceHeader."Error Description" := format(CustLedgerEntry."Posting Date", 0, '<Month,2>/<Day,2>/<Year4>');
                TempSalesInvoiceHeader."Certificate Serial No." := CustLedgerEntry."External Document No.";
                if TempSalesInvoiceHeader.Insert() then;
            until CustLedgerEntry.Next() = 0;

        if TempSalesInvoiceHeader.FindSet() then
            repeat
                ListOfAppliedDocNo += ',' + TempSalesInvoiceHeader."No.";
                ListOfAppliedDocType += ',' + TempSalesInvoiceHeader."Your Reference";
                ListOfAppliedPostingDate += ',' + TempSalesInvoiceHeader."Error Description";
                ListOfAppliedExtDocNo += ',' + TempSalesInvoiceHeader."Certificate Serial No.";
            until TempSalesInvoiceHeader.Next() = 0;


        ListOfAppliedDocNo := DelChr(ListOfAppliedDocNo, '<>', ',');
        ListOfAppliedDocType := DelChr(ListOfAppliedDocType, '<>', ',');
        ListOfAppliedPostingDate := DelChr(ListOfAppliedPostingDate, '<>', ',');
        ListOfAppliedExtDocNo := DelChr(ListOfAppliedExtDocNo, '<>', ',');

        if AppliedToDocNoFilter <> '' then begin
            TempIncomingDocument.URL := ListOfAppliedDocNo;
            TempIncomingDocument.Insert();

            TempIncomingDocument.SetFilter(URL, AppliedToDocNoFilter);
            if not TempIncomingDocument.FindFirst() then
                CurrReport.Skip();
        end;
    end;

    local procedure InitLines(DocumentNo: Code[20])
    var
        SalesInvLine: Record "Sales Invoice Line";
    begin
        SalesInvLine.SetCurrentKey(Type, "No.");
        SalesInvLine.SetRange("Document No.", DocumentNo);
        SalesInvLine.SetRange(Type, SalesInvLine.Type::Item);

        if SalesInvLine.FindSet() then
            repeat
                if SalesInvLine.Quantity > 0 then begin
                    SalesInvLine.CalcFields("ELB Shortcut Dimension 3 Code");

                    Line.Reset();
                    Line.SetRange("Document No.", DocumentNo);
                    if CalcType = CalcType::ProdClass then
                        Line.SetRange("Shortcut Dimension 2 Code", SalesInvLine."Shortcut Dimension 2 Code")
                    else if CalcType = CalcType::ProdLine then
                        Line.SetRange("ELB Shortcut Dimension 3 Code", SalesInvLine."ELB Shortcut Dimension 3 Code");

                    if Line.FindFirst() then begin
                        Line."Line Amount" += SalesInvLine."Line Amount";
                        Line.Modify();
                    end else begin
                        Line := SalesInvLine;
                        Line.Insert();
                    end;

                end;
            until SalesInvLine.Next() = 0;
    end;

    local procedure ApplyExtDocNoFilters(DocumentNo: Code[20])
    var
        TempSalesHeader: Record "Sales Invoice Header" temporary;
        TextVar: Text[250];
        i: Integer;
    begin
        if AppliedExtDocNoFilter = '' then
            exit;

        TextVar := ListOfAppliedExtDocNo;
        while (TextVar <> '') do begin
            i += 1;
            GetDocNoFromTextList(TextVar, TempSalesHeader."Posting Description");
            if TempSalesHeader."Posting Description" <> '' then begin
                TempSalesHeader."No." := Format(i);
                TempSalesHeader.Insert();
            end;
        end;

        TempSalesHeader.Reset();
        TempSalesHeader.SetFilter("Posting Description", AppliedExtDocNoFilter);
        if not TempSalesHeader.IsEmpty() then
            exit;

        Line.Reset();
        Line.SetRange("Document No.", DocumentNo);
        if not Line.IsEmpty() then
            Line.DeleteAll();

        CurrReport.Skip();
    end;

    local procedure GetDocNoFromTextList(var DocNoTextList: Text[250]; var FoundDocNo: Text[100])
    begin
        DocNoTextList := DelChr(DocNoTextList, '<>', ',');

        if DocNoTextList = '' then begin
            FoundDocNo := '';
            exit;
        end else if StrPos(DocNoTextList, ',') > 0 then begin
            FoundDocNo := CopyStr(DocNoTextList, 1, StrPos(DocNoTextList, ',') - 1);
            DocNoTextList := DelChr(CopyStr(DocNoTextList, StrPos(DocNoTextList, ',')), '<>', ',');
        end else begin
            FoundDocNo := DocNoTextList;
            DocNoTextList := '';
        end;
    end;

    local procedure ApplyExtDocDateFilters(DocumentNo: Code[20])
    var
        TempSalesHeader: Record "Sales Invoice Header" temporary;
        TextVar: Text[250];
        i: Integer;
    begin
        if AppliedExtDocPostingDateFilter = '' then
            exit;

        TextVar := ListOfAppliedPostingDate;
        while (TextVar <> '') do begin
            i += 1;
            GetDateFromTextList(TextVar, TempSalesHeader."Posting Date");
            if TempSalesHeader."Posting Date" <> 0D then begin
                TempSalesHeader."No." := Format(i);
                TempSalesHeader.Insert();
            end;
        end;

        TempSalesHeader.Reset();
        TempSalesHeader.SetFilter("Posting Date", AppliedExtDocPostingDateFilter);
        if not TempSalesHeader.IsEmpty() then
            exit;

        Line.Reset();
        Line.SetRange("Document No.", DocumentNo);
        if not Line.IsEmpty() then
            Line.DeleteAll();

        CurrReport.Skip();
    end;

    local procedure GetDateFromTextList(var DateTextList: Text[250]; var FoundDate: Date)
    var
        TypeHelper: Codeunit "Type Helper";
        Variant: Variant;
        DateText: Text[250];
    begin
        DateTextList := DelChr(DateTextList, '<>', ',');

        if DateTextList = '' then begin
            FoundDate := 0D;
            exit;
        end else if StrPos(DateTextList, ',') > 0 then begin
            DateText := CopyStr(DateTextList, 1, StrPos(DateTextList, ',') - 1);
            DateTextList := DelChr(CopyStr(DateTextList, StrPos(DateTextList, ',')), '<>', ',');
        end else begin
            DateText := DateTextList;
            DateTextList := '';
        end;

        FoundDate := 0D;
        Variant := FoundDate;
        if TypeHelper.Evaluate(Variant, DateText, '', 'en-US') then
            FoundDate := Variant;
    end;


    var
        TempGlobalSalesHeader: Record "Sales Invoice Header" temporary;
        AppliedToDocNoFilter: Text[250];
        ListOfAppliedDocNo: Text[250];
        ListOfAppliedDocType: Text[250];
        ListOfAppliedPostingDate: Text[250];
        ListOfAppliedExtDocNo: Text[250];
        RemainingAmount: Decimal;
        CalcType: Option ProdClass,ProdLine;
        CalcTypeCode: Code[20];
        AppliedExtDocNoFilter: Text[250];
        AppliedExtDocPostingDateFilter: Text[250];

}
