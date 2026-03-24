report 50104 "ELB Import Historical Sales"
{
    ApplicationArea = All;
    Caption = 'ELB Import Historical Sales';
    ProcessingOnly = true;
    // DefaultLayout = RDLC;
    // UsageCategory = Administration;
    // RDLCLayout = './src/Report/RDLC/Rep50104.ELBImportHistoricalSales.rdlc';

    dataset
    {
        dataitem(IntegerRecord; "Integer")
        {
            DataItemTableView = sorting(number);
            column(PostingDate; PostingDate) { }
            column(EntryType; EntryType) { }
            column(ItemNo; ItemNo) { }
            column(InvoiceNo; InvoiceNo) { }
            column(SourceName; SourceName) { }
            column(ItemDescription; ItemDescription) { }
            column(SourceNo; SourceNo) { }
            column(SalesAmt; SalesAmt) { }
            column(ProdClassCode; ProdClassCode) { }
            column(ProdLineCode; ProdLineCode) { }
            column(CustGroupCode; CustGroupCode) { }
            column(TerritoryCode; TerritoryCode) { }
            column(CompanyCode; CompanyCode) { }
            column(CustClassCode; CustClassCode) { }
            column(CostAmount; CostAmount) { }
            column(Quantity; Quantity) { }

            column(OriginalQuantity; OriginalQuantity) { }

            column(BackorderQty; BackorderQty) { }

            column(GrossProfit; GrossProfit) { }

            column(UPCCode; UPCCode) { }

            column(Margin; Margin) { }
            column(Price; Price) { }
            column(OrderNo; OrderNo) { }
            column(ErrorMessage; ErrorMessage) { }

            trigger OnPreDataItem()
            begin
                IntegerRecord.SetRange(Number, 1);

                if not ExcelTemplate then
                    IntegerRecord.SetRange(Number, 1, TotalRowsCount + 1);
            end;

            trigger OnAfterGetRecord()
            begin
                if not ExcelTemplate then
                    ProcessRecord(Number);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                field(ServerFileName; ExcelServerFileName)
                {
                    ApplicationArea = All;
                    Caption = 'File Name';
                    ToolTip = 'Specifies the File Name field.';

                    trigger OnAssistEdit()
                    begin
                        if not UploadIntoStream(UploadExcelMsg, '', 'Excel Files (*.xlsx)|*.xlsx', FromServerFileName, InStream) then
                            exit;

                        if FromServerFileName <> '' then
                            ExcelServerFileName := FileManagement.GetFileName(FromServerFileName)
                        else
                            Error(FileDoesNotExistErr);
                    end;

                }
                field(SheetName; ExcelSheetName)
                {
                    ApplicationArea = All;
                    Caption = 'Sheet Name';
                    ToolTip = 'Specifies the Sheet Name field.';

                    trigger OnAssistEdit()
                    begin
                        ExcelSheetName := TempExcelBuffer.SelectSheetsNameStream(InStream);
                        if ExcelSheetName = '' then
                            Error('');
                    end;

                }
                // field(Template; ExcelTemplate)
                // {
                //     ApplicationArea = All;
                //     Caption = 'Template';
                //     ToolTip = 'Specifies the Template field.';
                // }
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
        ELBSalesAnalysisLine: Record "ELB Sales Analysis Line";
        TempExcelBuffer: Record "Excel Buffer" temporary;
        FileManagement: Codeunit "File Management";
        TypeHelper: Codeunit "Type Helper";
        TotalRowsCount: Integer;
        PostingDate: Text[250];
        EntryType: Text[250];
        ItemNo: Text[250];
        InvoiceNo: Text[250];
        SourceName: Text[250];
        ItemDescription: Text[250];
        SourceNo: Text[250];
        SalesAmt: Text[250];
        ProdClassCode: Text[250];
        ProdLineCode: Text[250];
        CustGroupCode: Text[250];
        TerritoryCode: Text[250];
        CompanyCode: Text[250];
        CustClassCode: Text[250];
        CostAmount: Text[250];
        Quantity: Text[250];
        OriginalQuantity: Text[250];
        BackorderQty: Text[250];
        GrossProfit: Text[250];
        UPCCode: Text[250];
        Margin: Text[250];
        Price: Text[250];
        OrderNo: Text[250];
        ErrorMessage: Text;
        ExcelSheetName: Text;
        ExcelServerFileName: Text;
        FromServerFileName: Text;
        ExcelTemplate: Boolean;
        InStream: InStream;
        ProcessedRecords: Integer;
        UploadExcelMsg: Label 'Import File';
        FileDoesNotExistErr: Label 'File does not exist!';

    trigger OnPreReport()
    begin
        if ExcelTemplate then exit;

        ErrorMessage := TempExcelBuffer.OpenBookStream(InStream, ExcelSheetName);
        if ErrorMessage <> '' then
            Error(ErrorMessage);

        TempExcelBuffer.ReadSheet();

        TempExcelBuffer.FindFirst();
        TempExcelBuffer.SetFilter("Row No.", '<>1');
        TempExcelBuffer.SetRange("Column No.", TempExcelBuffer."Column No.");
        TotalRowsCount := TempExcelBuffer.Count;
        TempExcelBuffer.Reset();
    end;

    trigger OnPostReport()
    var
        Msg: Label 'File name:%1\Sheet name:%2\%3 records have been processed.';
    begin
        Message(Msg, ExcelServerFileName, ExcelSheetName, ProcessedRecords);
    end;

    local procedure GetFieldValue(RowNo: Integer; ColumnNo: Integer): Text[250]
    begin
        if TempExcelBuffer.Get(RowNo, ColumnNo) then
            exit(DelChr(TempExcelBuffer."Cell Value as Text", '=', ','));

        exit('');
    end;

    local procedure CheckColumnsName()
    begin
        PostingDate := GetFieldValue(1, 1);
        EntryType := GetFieldValue(1, 2);
        ItemNo := GetFieldValue(1, 3);
        InvoiceNo := GetFieldValue(1, 4);
        SourceName := GetFieldValue(1, 5);
        ItemDescription := GetFieldValue(1, 6);
        SourceNo := GetFieldValue(1, 7);
        SalesAmt := GetFieldValue(1, 8);
        ProdClassCode := GetFieldValue(1, 9);
        ProdLineCode := GetFieldValue(1, 10);
        CustGroupCode := GetFieldValue(1, 11);
        TerritoryCode := GetFieldValue(1, 12);
        CompanyCode := GetFieldValue(1, 13);
        CustClassCode := GetFieldValue(1, 14);
        CostAmount := GetFieldValue(1, 15);
        Quantity := GetFieldValue(1, 16);
        OriginalQuantity := GetFieldValue(1, 17);
        BackorderQty := GetFieldValue(1, 18);
        GrossProfit := GetFieldValue(1, 19);
        UPCCode := GetFieldValue(1, 20);
        Margin := GetFieldValue(1, 21);
        Price := GetFieldValue(1, 22);
        OrderNo := GetFieldValue(1, 23);

        CheckName('PostingDate', PostingDate);
        CheckName('EntryType', EntryType);
        CheckName('ItemNo', ItemNo);
        CheckName('InvoiceNo', InvoiceNo);
        CheckName('SourceName', SourceName);
        CheckName('ItemDescription', ItemDescription);
        CheckName('SourceNo', SourceNo);
        CheckName('SalesAmt', SalesAmt);
        CheckName('ProdClassCode', ProdClassCode);
        CheckName('ProdLineCode', ProdLineCode);
        CheckName('CustGroupCode', CustGroupCode);
        CheckName('TerritoryCode', TerritoryCode);
        CheckName('CompanyCode', CompanyCode);
        CheckName('CustClassCode', CustClassCode);
        CheckName('CostAmount', CostAmount);
        CheckName('Quantity', Quantity);
        CheckName('OriginalQuantity', OriginalQuantity);
        CheckName('BackorderQty', BackorderQty);
        CheckName('GrossProfit', GrossProfit);
        CheckName('UPCCode', UPCCode);
        CheckName('Margin', Margin);
        CheckName('Price', Price);
        CheckName('OrderNo', OrderNo);

    end;

    local procedure CheckName(ExpectedName: Text[250]; IncomingName: Text[250])
    begin
        if LowerCase(DelChr(ExpectedName)) <> DelChr(LowerCase(DelChr(IncomingName)), '=', '.') then
            Error('%1 is not expected column name!', IncomingName);
    end;

    local procedure ProcessRecord(RowNo: Integer)
    var
        SalesAnalysisLine: Record "ELB Sales Analysis Line";
        UpsertRecordHelper: Codeunit "ELB Upsert Record Helper";
        TextVar: Text[2550];
    begin
        if ExcelTemplate then exit;
        if RowNo = 1 then begin
            CheckColumnsName();
            exit;
        end;

        PostingDate := GetFieldValue(RowNo, 1);
        EntryType := GetFieldValue(RowNo, 2);
        ItemNo := GetFieldValue(RowNo, 3);
        InvoiceNo := GetFieldValue(RowNo, 4);
        SourceName := GetFieldValue(RowNo, 5);
        ItemDescription := GetFieldValue(RowNo, 6);
        SourceNo := GetFieldValue(RowNo, 7);
        SalesAmt := GetFieldValue(RowNo, 8);
        ProdClassCode := GetFieldValue(RowNo, 9);
        ProdLineCode := GetFieldValue(RowNo, 10);
        CustGroupCode := GetFieldValue(RowNo, 11);
        TerritoryCode := GetFieldValue(RowNo, 12);
        CompanyCode := GetFieldValue(RowNo, 13);
        CustClassCode := GetFieldValue(RowNo, 14);
        CostAmount := GetFieldValue(RowNo, 15);
        Quantity := GetFieldValue(RowNo, 16);
        OriginalQuantity := GetFieldValue(RowNo, 17);
        BackorderQty := GetFieldValue(RowNo, 18);
        GrossProfit := GetFieldValue(RowNo, 19);
        UPCCode := GetFieldValue(RowNo, 20);
        Margin := GetFieldValue(RowNo, 21);
        Price := GetFieldValue(RowNo, 22);
        OrderNo := GetFieldValue(RowNo, 23);

        ErrorMessage := '';
        Clear(SalesAnalysisLine);

        UpsertRecordHelper.OpenContextRecord(Database::"ELB Sales Analysis Line");
        UpsertRecordHelper.SetRunModeValidateField();

        //EntryNo
        SalesAnalysisLine."Entry No." := 0;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Entry No."), '0', false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //EntryType
        SalesAnalysisLine."Entry Type" := SalesAnalysisLine."Entry Type"::Sales;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Entry Type"), EntryType, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //OrderNo
        SalesAnalysisLine."Order No." := OrderNo;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Order No."), OrderNo, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //ItemNo
        SalesAnalysisLine."Item No." := ItemNo;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Item No."), ItemNo, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //ItemDescription
        SalesAnalysisLine."Item Description" := ItemDescription;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Item Description"), ItemDescription, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //InvoiceNo
        SalesAnalysisLine."Invoice No." := InvoiceNo;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Invoice No."), InvoiceNo, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //Quantity
        SalesAnalysisLine.Quantity := TextToDecimal(Quantity);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Quantity), Quantity, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //OriginalQuantity
        SalesAnalysisLine."Original Quantity" := TextToDecimal(OriginalQuantity);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Original Quantity"), OriginalQuantity, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //BackorderQty
        SalesAnalysisLine."Calc. Quantity" := TextToDecimal(BackorderQty);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Calc. Quantity"), BackorderQty, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //SourceNo
        SalesAnalysisLine."Source No." := SourceNo;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Source No."), SourceNo, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //SourceName
        SalesAnalysisLine."Source Name" := SourceName;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Source Name"), SourceName, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // Price
        SalesAnalysisLine.Price := TextToDecimal(Price);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Price), Price, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // GrossProfit
        SalesAnalysisLine."Gross Profit" := TextToDecimal(GrossProfit);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Gross Profit"), GrossProfit, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // Margin
        SalesAnalysisLine.Margin := TextToDecimal(Margin);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Margin), Margin, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // SalesAmt
        SalesAnalysisLine."Sales Amount (Actual)" := TextToDecimal(SalesAmt);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Sales Amount (Actual)"), SalesAmt, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // CostAmount
        SalesAnalysisLine."Cost Amount (Actual)" := TextToDecimal(CostAmount);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Cost Amount (Actual)"), CostAmount, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;


        // CustGroupCode
        SalesAnalysisLine."Dimension 1 Code" := CustGroupCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 1 Code"), CustGroupCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // ProdClassCode
        SalesAnalysisLine."Dimension 2 Code" := ProdClassCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 2 Code"), ProdClassCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // ProdLineCode
        SalesAnalysisLine."Dimension 3 Code" := ProdLineCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 3 Code"), ProdLineCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // TerritoryCode
        SalesAnalysisLine."Dimension 4 Code" := TerritoryCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 4 Code"), TerritoryCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // CompanyCode
        SalesAnalysisLine."Dimension 5 Code" := CompanyCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 5 Code"), CompanyCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        // CustClassCode
        SalesAnalysisLine."Dimension 6 Code" := CustClassCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Dimension 6 Code"), CustClassCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //PostingDate  
        if (StrLen(PostingDate) > 10) and (StrPos(PostingDate, '00:') > 8) then
            PostingDate := DelChr(CopyStr(PostingDate, 1, StrPos(PostingDate, '00:') - 1));

        SalesAnalysisLine."Posting Date" := TextToDate(PostingDate);
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Posting Date"), PostingDate, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //OrderDate
        SalesAnalysisLine."Order Date" := SalesAnalysisLine."Posting Date";
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Order Date"), PostingDate, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //DocumentDate
        SalesAnalysisLine."Document Date" := SalesAnalysisLine."Posting Date";
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Document Date"), PostingDate, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //UPCCode
        SalesAnalysisLine."Reference No." := UPCCode;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo("Reference No."), UPCCode, false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //Type
        SalesAnalysisLine.Type := SalesAnalysisLine.Type::Manual;
        // UpsertRecordHelper.SetContextFieldValue(ELBSalesAnalysisLine.FieldNo(Type), '1', false);
        // if not UpsertRecordHelper.Run() then begin
        //     ErrorMessage := GetLastErrorText();
        //     exit;
        // end;

        //Insert record
        SalesAnalysisLine.Insert(true);
        // UpsertRecordHelper.SetRunModeInsertRecord();
        // if UpsertRecordHelper.Run() then
        //     Commit()
        // else
        //     ErrorMessage := GetLastErrorText();

        ProcessedRecords += 1;
    end;

    local procedure TextToDecimal(TextVar: Text[250]): Decimal
    var
        DecimalVar: Decimal;
        Variant: Variant;
    begin
        Variant := DecimalVar;
        TypeHelper.Evaluate(Variant, TextVar, '', 'en-US');
        DecimalVar := Variant;
        exit(DecimalVar);
    end;

    local procedure TextToDate(TextVar: Text[250]): Date
    var
        DateVar: Date;
        Variant: Variant;
    begin
        Variant := DateVar;
        TypeHelper.Evaluate(Variant, TextVar, '', 'en-US');
        DateVar := Variant;
        exit(DateVar);
    end;
}